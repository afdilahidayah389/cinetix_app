import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/database_helper.dart';
import '../../helpers/session_helper.dart';
import '../../models/booking_model.dart';
import '../../models/movie_model.dart';
import '../../models/schedule_model.dart';
import 'eticket_page.dart';

class CheckoutPage extends StatefulWidget {
  final MovieModel movie;
  final ScheduleModel schedule;
  final String selectedBranch;
  final List<String> selectedSeats;
  final double totalBayar;

  const CheckoutPage({
    super.key,
    required this.movie,
    required this.schedule,
    required this.selectedBranch,
    required this.selectedSeats,
    required this.totalBayar,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final List<String> _paymentMethods = ['QRIS', 'E-Wallet', 'Transfer Bank'];
  late String _selectedPayment;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _selectedPayment = _paymentMethods[0];
  }

  String _formatTanggal(String rawDate) {
    try {
      final dt = DateTime.parse(rawDate);
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return rawDate;
    }
  }

  String _generateKodeBooking() {
    final now = DateTime.now();
    final dateStr = DateFormat('yyyyMMdd').format(now);
    final randomDigits = (100 + Random().nextInt(900)).toString();
    return 'CTX-$dateStr-$randomDigits';
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final userId = await SessionHelper.getUserId();
      if (userId == null) {
        throw Exception('Sesi pengguna tidak valid. Silakan login kembali.');
      }

      final kodeBooking = _generateKodeBooking();
      final waktuPesan = DateTime.now().toIso8601String();

      final booking = BookingModel(
        kodeBooking: kodeBooking,
        userId: userId,
        scheduleId: widget.schedule.id!,
        kursi: widget.selectedSeats.join(','),
        jumlahTiket: widget.selectedSeats.length,
        totalBayar: widget.totalBayar,
        metodeBayar: _selectedPayment,
        waktuPesan: waktuPesan,
      );

      final bookingId = await DatabaseHelper.instance.insertBooking(booking);

      // Fetch joined booking data for ETicket Page
      final userBookings = await DatabaseHelper.instance.getBookingsByUser(userId);
      final fullBooking = userBookings.firstWhere(
        (b) => b.id == bookingId,
        orElse: () => booking.copyWith(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembayaran Berhasil! E-Ticket diterbitkan.'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate to ETicketPage replacing checkout stack
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ETicketPage(booking: fullBooking),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memproses pembayaran: ${e.toString()}'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: const Text(
          'Konfirmasi Pembayaran',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cinema & Movie Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.amber, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        widget.selectedBranch,
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white12, height: 20),
                  Text(
                    widget.movie.judul,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow(
                    icon: Icons.movie_outlined,
                    label: 'Studio',
                    value: widget.schedule.studio,
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryRow(
                    icon: Icons.calendar_today,
                    label: 'Tanggal Tayang',
                    value: _formatTanggal(widget.schedule.tanggal),
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryRow(
                    icon: Icons.access_time,
                    label: 'Jam Tayang',
                    value: '${widget.schedule.jam} WIB',
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryRow(
                    icon: Icons.chair,
                    label: 'Nomor Kursi',
                    value: widget.selectedSeats.join(', '),
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryRow(
                    icon: Icons.confirmation_number,
                    label: 'Jumlah Tiket',
                    value: '${widget.selectedSeats.length} Tiket',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Rincian Biaya Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rincian Biaya',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Harga per tiket (${widget.selectedSeats.length}x)',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                      ),
                      Text(
                        currencyFormatter.format(widget.movie.harga),
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Biaya Layanan / Admin',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                      ),
                      const Text(
                        'Gratis (Rp 0)',
                        style: TextStyle(color: Colors.greenAccent, fontSize: 13),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white12, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Bayar',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        currencyFormatter.format(widget.totalBayar),
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Payment Methods Card
            const Text(
              'Metode Pembayaran',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Column(
              children: _paymentMethods.map((method) {
                final isSelected = _selectedPayment == method;
                IconData icon;
                if (method == 'QRIS') {
                  icon = Icons.qr_code_2;
                } else if (method == 'E-Wallet') {
                  icon = Icons.account_balance_wallet;
                } else {
                  icon = Icons.account_balance;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? Colors.amber : Colors.white12,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: RadioListTile<String>(
                      value: method,
                      // ignore: deprecated_member_use
                      groupValue: _selectedPayment,
                      activeColor: Colors.amber,
                      title: Text(
                        method,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      secondary: Icon(icon, color: isSelected ? Colors.amber : Colors.white54),
                      // ignore: deprecated_member_use
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedPayment = val;
                          });
                        }
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _isProcessing ? null : _processPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isProcessing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
                  )
                : const Text(
                    'BAYAR & TERBITKAN E-TICKET',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 16),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 13,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
