import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../models/booking_model.dart';
import 'home_page.dart';

class ETicketPage extends StatelessWidget {
  final BookingModel booking;

  const ETicketPage({
    super.key,
    required this.booking,
  });

  String _formatTanggal(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '-';
    try {
      final dt = DateTime.parse(rawDate);
      return DateFormat('EEE, d MMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return rawDate;
    }
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  void _copyReceiptToClipboard(BuildContext context) {
    final receiptText = '''
========================================
             CINETIX E-TICKET           
========================================
Kode Booking : ${booking.kodeBooking}
Waktu Pesan  : ${booking.waktuPesan}
Penonton     : ${booking.userNama ?? '-'} (${booking.userEmail ?? '-'})

----------------------------------------
Film         : ${booking.movieJudul ?? '-'}
Studio       : ${booking.scheduleStudio ?? '-'}
Tanggal      : ${_formatTanggal(booking.scheduleTanggal)}
Jam Tayang   : ${booking.scheduleJam ?? '-'} WIB
Kursi        : ${booking.kursi}
Jumlah Tiket : ${booking.jumlahTiket}
----------------------------------------
Metode Bayar : ${booking.metodeBayar}
TOTAL BAYAR  : ${_formatCurrency(booking.totalBayar)}
========================================
 Terima kasih telah memesan di CineTix! 
 Selamat Menonton & Nikmati Film Anda. 
========================================
''';

    Clipboard.setData(ClipboardData(text: receiptText));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Struk tiket berhasil disalin ke Clipboard!'),
        backgroundColor: Colors.amber,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: const Text(
          'E-Ticket Bioskop',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.amber),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
              (route) => false,
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Boarding Pass Ticket Container
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.5), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  // Header Ticket Pass
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    color: Colors.amber,
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.movie_filter_rounded, color: Colors.black, size: 24),
                            SizedBox(width: 8),
                            Text(
                              'CINETIX DIGITAL PASS',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          booking.kodeBooking,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Movie & Schedule Details
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.movieJudul ?? 'Judul Film',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTicketDetail(
                                label: 'STUDIO',
                                value: booking.scheduleStudio ?? '-',
                              ),
                            ),
                            Expanded(
                              child: _buildTicketDetail(
                                label: 'TANGGAL',
                                value: _formatTanggal(booking.scheduleTanggal),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTicketDetail(
                                label: 'JAM TAYANG',
                                value: '${booking.scheduleJam ?? '-'} WIB',
                              ),
                            ),
                            Expanded(
                              child: _buildTicketDetail(
                                label: 'KURSI (${booking.jumlahTiket})',
                                value: booking.kursi,
                                highlight: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: _buildTicketDetail(
                                label: 'PEMBAYARAN',
                                value: booking.metodeBayar,
                              ),
                            ),
                            Expanded(
                              child: _buildTicketDetail(
                                label: 'TOTAL BAYAR',
                                value: _formatCurrency(booking.totalBayar),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Perforated Line Visual Divider
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0F172A),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final dashCount = (constraints.maxWidth / 10).floor();
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(dashCount, (_) {
                                return SizedBox(
                                  width: 5,
                                  height: 2,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3)),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                      Container(
                        width: 12,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0F172A),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Simulated Barcode / QR Code Area
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              // Simulated Barcode Pattern
                              SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: List.generate(35, (index) {
                                    return Container(
                                      width: (index % 3 == 0) ? 4.0 : (index % 2 == 0) ? 2.0 : 1.0,
                                      height: 50,
                                      color: Colors.black,
                                    );
                                  }),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                booking.kodeBooking,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tunjukkan QR/Barcode ini kepada petugas studio',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Copy Receipt Button
            OutlinedButton.icon(
              onPressed: () => _copyReceiptToClipboard(context),
              icon: const Icon(Icons.copy, color: Colors.amber),
              label: const Text(
                'Salin Struk Tiket',
                style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.amber, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Back to Home Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomePage()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.home, color: Colors.black),
              label: const Text(
                'Kembali ke Beranda',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketDetail({
    required String label,
    required String value,
    bool highlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: highlight ? Colors.amber : Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
