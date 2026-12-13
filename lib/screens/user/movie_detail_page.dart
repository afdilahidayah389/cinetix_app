import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../database/database_helper.dart';
import '../../models/movie_model.dart';
import '../../models/schedule_model.dart';
import 'seat_selection_page.dart';

class MovieDetailPage extends StatefulWidget {
  final MovieModel movie;
  final String selectedBranch;

  const MovieDetailPage({
    super.key,
    required this.movie,
    required this.selectedBranch,
  });

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  List<ScheduleModel> _schedules = [];
  ScheduleModel? _selectedSchedule;
  bool _isLoadingSchedules = true;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    if (widget.movie.id != null) {
      final list = await DatabaseHelper.instance.getSchedulesByMovie(
        widget.movie.id!,
      );
      if (!mounted) return;
      setState(() {
        _schedules = list;
        _isLoadingSchedules = false;
      });
    } else {
      setState(() {
        _isLoadingSchedules = false;
      });
    }
  }

  String _formatTanggal(String rawDate) {
    try {
      final dt = DateTime.parse(rawDate);
      return DateFormat('EEE, d MMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return rawDate;
    }
  }

  Widget _buildFallbackPoster() {
    return Container(
      color: const Color(0xFF334155),
      child: const Center(
        child: Icon(Icons.local_movies_rounded, size: 80, color: Colors.amber),
      ),
    );
  }

  Widget _buildPosterBanner() {
    final path = widget.movie.posterPath;
    if (path != null && path.isNotEmpty) {
      if (kIsWeb ||
          path.startsWith('http://') ||
          path.startsWith('https://') ||
          path.startsWith('blob:') ||
          path.startsWith('data:image')) {
        return Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackPoster(),
        );
      } else if (File(path).existsSync()) {
        return Image.file(File(path), fit: BoxFit.cover);
      }
    }
    return _buildFallbackPoster();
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
        title: Text(
          widget.movie.judul,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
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
            // Header Poster Banner
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(child: _buildPosterBanner()),
                  // Rating Badge Overlay
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber, width: 1.5),
                      ),
                      child: Text(
                        widget.movie.ratingUsia,
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Judul & Price Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.movie.judul,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  currencyFormatter.format(widget.movie.harga),
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Branch info
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text(
                  widget.selectedBranch,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Chips: Genre, Durasi, Rating
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  backgroundColor: const Color(0xFF1E293B),
                  side: const BorderSide(color: Colors.white24),
                  avatar: const Icon(
                    Icons.category,
                    color: Colors.amber,
                    size: 16,
                  ),
                  label: Text(
                    widget.movie.genre,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                Chip(
                  backgroundColor: const Color(0xFF1E293B),
                  side: const BorderSide(color: Colors.white24),
                  avatar: const Icon(
                    Icons.timer,
                    color: Colors.amber,
                    size: 16,
                  ),
                  label: Text(
                    '${widget.movie.durasi} Menit',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                Chip(
                  backgroundColor: const Color(0xFF1E293B),
                  side: const BorderSide(color: Colors.amber),
                  avatar: const Icon(
                    Icons.verified_user,
                    color: Colors.amber,
                    size: 16,
                  ),
                  label: Text(
                    'Rating ${widget.movie.ratingUsia}',
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Sinopsis Section
            const Text(
              'Sinopsis Film',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                (widget.movie.sinopsis != null &&
                        widget.movie.sinopsis!.isNotEmpty)
                    ? widget.movie.sinopsis!
                    : 'Belum ada sinopsis tersedia untuk film ini.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Schedule Selection Section
            const Text(
              'Pilih Jadwal Tayang',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _isLoadingSchedules
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.amber),
                  )
                : _schedules.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.amber),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Belum ada jadwal tayang tersedia untuk film ini.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: _schedules.map((sched) {
                      final isSelected = _selectedSchedule?.id == sched.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedSchedule = sched;
                            });
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.amber.withValues(alpha: 0.15)
                                  : const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.amber
                                    : Colors.white12,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // ignore: deprecated_member_use
                                Radio<ScheduleModel>(
                                  value: sched,
                                  // ignore: deprecated_member_use
                                  groupValue: _selectedSchedule,
                                  activeColor: Colors.amber,
                                  // ignore: deprecated_member_use
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedSchedule = val;
                                    });
                                  },
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sched.studio,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 12,
                                            color: Colors.amber,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _formatTanggal(sched.tanggal),
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.7,
                                              ),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          const Icon(
                                            Icons.access_time,
                                            size: 12,
                                            color: Colors.amber,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${sched.jam} WIB',
                                            style: const TextStyle(
                                              color: Colors.amber,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
            onPressed: _selectedSchedule == null
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SeatSelectionPage(
                          movie: widget.movie,
                          schedule: _selectedSchedule!,
                          selectedBranch: widget.selectedBranch,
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
              _selectedSchedule == null ? 'PILIH JADWAL DAHULU' : 'PILIH KURSI',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _selectedSchedule == null
                    ? Colors.white38
                    : Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
