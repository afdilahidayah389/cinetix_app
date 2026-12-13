import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../database/database_helper.dart';
import '../../models/movie_model.dart';
import '../../models/schedule_model.dart';

class FormMoviePage extends StatefulWidget {
  final MovieModel? movie;

  const FormMoviePage({super.key, this.movie});

  @override
  State<FormMoviePage> createState() => _FormMoviePageState();
}

class _FormMoviePageState extends State<FormMoviePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _judulController;
  late TextEditingController _durasiController;
  late TextEditingController _hargaController;
  late TextEditingController _sinopsisController;

  final List<String> _genres = [
    'Sci-Fi',
    'Comedy',
    'Animation',
    'Horror',
    'Action',
    'Drama',
    'Romance',
    'Thriller',
  ];
  late String _selectedGenre;

  final List<String> _ratings = ['SU', '13+', '17+'];
  late String _selectedRating;

  String? _posterPath;
  bool _isSaving = false;
  int? _savedMovieId;

  // Schedule Management States
  List<ScheduleModel> _schedules = [];
  bool _isLoadingSchedules = false;

  final List<String> _studios = [
    'Studio 1 (IMAX)',
    'Studio 2',
    'Studio 3',
    'Premiere',
  ];
  String _selectedStudio = 'Studio 1 (IMAX)';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 14, minute: 0);

  @override
  void initState() {
    super.initState();

    final m = widget.movie;
    _savedMovieId = m?.id;
    _judulController = TextEditingController(text: m?.judul ?? '');
    _durasiController = TextEditingController(
      text: m != null ? '${m.durasi}' : '',
    );
    _hargaController = TextEditingController(
      text: m != null ? '${m.harga.toInt()}' : '',
    );
    _sinopsisController = TextEditingController(text: m?.sinopsis ?? '');

    _selectedGenre = (m != null && _genres.contains(m.genre))
        ? m.genre
        : _genres[0];
    _selectedRating = (m != null && _ratings.contains(m.ratingUsia))
        ? m.ratingUsia
        : _ratings[0];
    _posterPath = m?.posterPath;

    if (_savedMovieId != null) {
      _loadSchedules();
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _durasiController.dispose();
    _hargaController.dispose();
    _sinopsisController.dispose();
    super.dispose();
  }

  Future<void> _loadSchedules() async {
    if (_savedMovieId == null) return;
    setState(() {
      _isLoadingSchedules = true;
    });

    final list = await DatabaseHelper.instance.getSchedulesByMovie(
      _savedMovieId!,
    );
    if (!mounted) return;

    setState(() {
      _schedules = list;
      _isLoadingSchedules = false;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          final mimeType = pickedFile.mimeType ?? 'image/jpeg';
          final base64Str = base64Encode(bytes);
          setState(() {
            _posterPath = 'data:$mimeType;base64,$base64Str';
          });
        } else {
          setState(() {
            _posterPath = pickedFile.path;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: ${e.toString()}'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pilih Sumber Poster Film',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.camera);
                  },
                  icon: const Icon(Icons.camera_alt, color: Colors.black),
                  label: const Text(
                    'Kamera',
                    style: TextStyle(color: Colors.black),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.gallery);
                  },
                  icon: const Icon(Icons.photo_library, color: Colors.black),
                  label: const Text(
                    'Galeri',
                    style: TextStyle(color: Colors.black),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final judul = _judulController.text.trim();
      final durasi = int.parse(_durasiController.text.trim());
      final harga = double.parse(_hargaController.text.trim());
      final sinopsis = _sinopsisController.text.trim();

      final movie = MovieModel(
        id: _savedMovieId,
        judul: judul,
        genre: _selectedGenre,
        durasi: durasi,
        ratingUsia: _selectedRating,
        harga: harga,
        posterPath: _posterPath,
        sinopsis: sinopsis,
      );

      if (_savedMovieId == null) {
        final newId = await DatabaseHelper.instance.insertMovie(movie);
        _savedMovieId = newId;
      } else {
        await DatabaseHelper.instance.updateMovie(movie);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.movie == null
                ? 'Film berhasil ditambahkan! Anda kini dapat menambah jadwal tayang.'
                : 'Data film berhasil diperbarui!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      await _loadSchedules();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan film: ${e.toString()}'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // Schedule Management Methods
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.amber,
              onPrimary: Colors.black,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.amber,
              onPrimary: Colors.black,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _addSchedule() async {
    if (_savedMovieId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Simpan data film terlebih dahulu sebelum menambah jadwal.',
          ),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final hourStr = _selectedTime.hour.toString().padLeft(2, '0');
    final minuteStr = _selectedTime.minute.toString().padLeft(2, '0');
    final timeStr = '$hourStr:$minuteStr';

    final schedule = ScheduleModel(
      movieId: _savedMovieId!,
      studio: _selectedStudio,
      tanggal: dateStr,
      jam: timeStr,
    );

    await DatabaseHelper.instance.insertSchedule(schedule);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Jadwal tayang baru berhasil ditambahkan!'),
        backgroundColor: Colors.green,
      ),
    );

    _loadSchedules();
  }

  Future<void> _deleteSchedule(int scheduleId) async {
    await DatabaseHelper.instance.deleteSchedule(scheduleId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Jadwal tayang berhasil dihapus.'),
        backgroundColor: Colors.green,
      ),
    );
    _loadSchedules();
  }

  Widget _buildPosterContent() {
    Widget? imageWidget;

    if (_posterPath != null && _posterPath!.isNotEmpty) {
      if (kIsWeb ||
          _posterPath!.startsWith('http://') ||
          _posterPath!.startsWith('https://') ||
          _posterPath!.startsWith('blob:') ||
          _posterPath!.startsWith('data:image')) {
        imageWidget = Image.network(
          _posterPath!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(Icons.broken_image, color: Colors.white54, size: 36),
          ),
        );
      } else if (File(_posterPath!).existsSync()) {
        imageWidget = Image.file(File(_posterPath!), fit: BoxFit.cover);
      }
    }

    if (imageWidget != null) {
      return Stack(
        children: [
          Positioned.fill(child: imageWidget),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.black.withValues(alpha: 0.7),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: const Text(
                'Ubah Poster',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.add_a_photo, color: Colors.amber, size: 36),
        const SizedBox(height: 8),
        Text(
          'Unggah Poster\n(Kamera / Galeri)',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditMode = widget.movie != null || _savedMovieId != null;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Text(
          isEditMode ? 'Edit Film & Jadwal' : 'Tambah Film Baru',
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Poster Selector Section
              const Text(
                'Poster Film',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Container(
                    width: 140,
                    height: 190,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.amber.withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _buildPosterContent(),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Judul Film
              _buildTextField(
                controller: _judulController,
                label: 'Judul Film',
                icon: Icons.title,
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Masukkan judul film'
                    : null,
              ),
              const SizedBox(height: 16),

              // Row Genre & Rating Usia
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Genre',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedGenre,
                              dropdownColor: const Color(0xFF1E293B),
                              isExpanded: true,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                              icon: const Icon(
                                Icons.arrow_drop_down,
                                color: Colors.amber,
                              ),
                              items: _genres
                                  .map(
                                    (g) => DropdownMenuItem(
                                      value: g,
                                      child: Text(g),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null)
                                  setState(() => _selectedGenre = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rating Usia',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedRating,
                              dropdownColor: const Color(0xFF1E293B),
                              isExpanded: true,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                              icon: const Icon(
                                Icons.arrow_drop_down,
                                color: Colors.amber,
                              ),
                              items: _ratings
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r,
                                      child: Text(r),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null)
                                  setState(() => _selectedRating = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Durasi & Harga Tiket
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _durasiController,
                      label: 'Durasi (Menit)',
                      icon: Icons.timer,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty)
                          return 'Masukkan durasi';
                        if (int.tryParse(val.trim()) == null)
                          return 'Angka tak valid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _hargaController,
                      label: 'Harga Tiket (Rp)',
                      icon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty)
                          return 'Masukkan harga';
                        if (double.tryParse(val.trim()) == null)
                          return 'Angka tak valid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Sinopsis Film
              _buildTextField(
                controller: _sinopsisController,
                label: 'Sinopsis Film',
                icon: Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Save Button for Movie Form
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveMovie,
                  icon: const Icon(Icons.save, color: Colors.black),
                  label: Text(
                    isEditMode ? 'SIMPAN PERUBAHAN FILM' : 'SIMPAN FILM BARU',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              // Manage Schedules Section (Available if savedMovieId != null)
              if (_savedMovieId != null) ...[
                const Divider(color: Colors.white24, height: 40),
                const Text(
                  'Kelola Jadwal Tayang Film',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tambah atau hapus jadwal penayangan film di studio bioskop.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),

                // Form Tambah Jadwal Baru
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tambah Jadwal Baru',
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Studio Dropdown
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedStudio,
                            dropdownColor: const Color(0xFF1E293B),
                            isExpanded: true,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: Colors.amber,
                            ),
                            items: _studios
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null)
                                setState(() => _selectedStudio = val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Date & Time Pickers
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickDate,
                              icon: const Icon(
                                Icons.calendar_today,
                                color: Colors.amber,
                                size: 16,
                              ),
                              label: Text(
                                DateFormat('dd MMM yyyy').format(_selectedDate),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.white24),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickTime,
                              icon: const Icon(
                                Icons.access_time,
                                color: Colors.amber,
                                size: 16,
                              ),
                              label: Text(
                                '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')} WIB',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.white24),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _addSchedule,
                          icon: const Icon(
                            Icons.add,
                            color: Colors.black,
                            size: 18,
                          ),
                          label: const Text(
                            'Tambah Jadwal Ini',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Daftar Jadwal Exists
                const Text(
                  'Daftar Jadwal Saat Ini:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),

                _isLoadingSchedules
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.amber),
                      )
                    : _schedules.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text(
                            'Belum ada jadwal tayang.',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: _schedules.map((sched) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sched.studio,
                                        style: const TextStyle(
                                          color: Colors.amber,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        'Tanggal: ${sched.tanggal} • Jam: ${sched.jam} WIB',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.redAccent,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      if (sched.id != null) {
                                        _deleteSchedule(sched.id!);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
        prefixIcon: Icon(icon, color: Colors.amber),
        filled: true,
        fillColor: const Color(0xFF1E293B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: validator,
    );
  }
}
