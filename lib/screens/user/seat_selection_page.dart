import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/database_helper.dart';
import '../../models/movie_model.dart';
import '../../models/schedule_model.dart';
import 'checkout_page.dart';

class SeatSelectionPage extends StatefulWidget {
  final MovieModel movie;
  final ScheduleModel schedule;
  final String selectedBranch;

  const SeatSelectionPage({
    super.key,
    required this.movie,
    required this.schedule,
    required this.selectedBranch,
  });

  @override
  State<SeatSelectionPage> createState() => _SeatSelectionPageState();
}

class _SeatSelectionPageState extends State<SeatSelectionPage> {
  final List<String> _rows = ['A', 'B', 'C', 'D', 'E', 'F'];

  List<String> _bookedSeats = [];
  final List<String> _selectedSeats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBookedSeats();
  }

  Future<void> _fetchBookedSeats() async {
    if (widget.schedule.id != null) {
      final list = await DatabaseHelper.instance.getBookedSeats(widget.schedule.id!);
      if (!mounted) return;
      setState(() {
        _bookedSeats = list;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleSeat(String seatCode) {
    if (_bookedSeats.contains(seatCode)) return;

    setState(() {
      if (_selectedSeats.contains(seatCode)) {
        _selectedSeats.remove(seatCode);
      } else {
        _selectedSeats.add(seatCode);
      }
      _selectedSeats.sort();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final double totalHarga = _selectedSeats.length * widget.movie.harga;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.movie.judul,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              '${widget.schedule.studio} • ${widget.schedule.jam} WIB',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                    child: Column(
                      children: [
                        // Cinema Screen Visual Indicator
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.amber.withValues(alpha: 0.6),
                                Colors.amber.withValues(alpha: 0.1),
                              ],
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(32),
                              topRight: Radius.circular(32),
                            ),
                            border: Border(
                              top: BorderSide(color: Colors.amber.shade400, width: 4),
                            ),
                          ),
                          child: const Text(
                            'LAYAR BIOSKOP',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.amber,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Seat Legend
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildLegendItem(
                              color: const Color(0xFF334155),
                              borderColor: Colors.white24,
                              textColor: Colors.white,
                              label: 'Tersedia',
                            ),
                            _buildLegendItem(
                              color: Colors.amber,
                              borderColor: Colors.amber,
                              textColor: Colors.black,
                              label: 'Dipilih',
                            ),
                            _buildLegendItem(
                              color: Colors.redAccent,
                              borderColor: Colors.redAccent,
                              textColor: Colors.white,
                              label: 'Terisi',
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // 6x8 Seats Grid Layout
                        Column(
                          children: _rows.map((rowLabel) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Row label left
                                  SizedBox(
                                    width: 24,
                                    child: Text(
                                      rowLabel,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Seats 1 to 4
                                  ...List.generate(4, (colIndex) {
                                    final seatCode = '$rowLabel${colIndex + 1}';
                                    return _buildSeatTile(seatCode);
                                  }),

                                  // Center Aisle Gap
                                  const SizedBox(width: 24),

                                  // Seats 5 to 8
                                  ...List.generate(4, (colIndex) {
                                    final seatCode = '$rowLabel${colIndex + 5}';
                                    return _buildSeatTile(seatCode);
                                  }),

                                  const SizedBox(width: 8),
                                  // Row label right
                                  SizedBox(
                                    width: 24,
                                    child: Text(
                                      rowLabel,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Summary & Checkout CTA
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kursi Dipilih (${_selectedSeats.length}):',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _selectedSeats.isEmpty ? '-' : _selectedSeats.join(', '),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Total Harga:',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currencyFormatter.format(totalHarga),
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
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _selectedSeats.isEmpty
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CheckoutPage(
                                          movie: widget.movie,
                                          schedule: widget.schedule,
                                          selectedBranch: widget.selectedBranch,
                                          selectedSeats: _selectedSeats,
                                          totalBayar: totalHarga,
                                        ),
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              disabledBackgroundColor: Colors.grey.shade800,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'LANJUT PEMBAYARAN',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _selectedSeats.isEmpty ? Colors.white38 : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required Color borderColor,
    required Color textColor,
    required String label,
  }) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSeatTile(String seatCode) {
    final isBooked = _bookedSeats.contains(seatCode);
    final isSelected = _selectedSeats.contains(seatCode);

    Color color;
    Color borderColor;
    Color textColor;

    if (isBooked) {
      color = Colors.redAccent;
      borderColor = Colors.redAccent;
      textColor = Colors.white;
    } else if (isSelected) {
      color = Colors.amber;
      borderColor = Colors.amber;
      textColor = Colors.black;
    } else {
      color = const Color(0xFF334155);
      borderColor = Colors.white24;
      textColor = Colors.white;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3.0),
      child: InkWell(
        onTap: isBooked ? null : () => _toggleSeat(seatCode),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: borderColor),
          ),
          child: Center(
            child: Text(
              seatCode,
              style: TextStyle(
                color: textColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
