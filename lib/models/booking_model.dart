class BookingModel {
  final int? id;
  final String kodeBooking;
  final int userId;
  final int scheduleId;
  final String kursi; // e.g. "C4,C5"
  final int jumlahTiket;
  final double totalBayar;
  final String metodeBayar; // 'QRIS', 'E-Wallet', 'Transfer Bank'
  final String waktuPesan; // ISO-8601

  // Joined fields for convenience in display & reports
  final String? movieJudul;
  final String? movieGenre;
  final int? movieDurasi;
  final String? movieRatingUsia;
  final String? moviePosterPath;
  final String? scheduleStudio;
  final String? scheduleTanggal;
  final String? scheduleJam;
  final String? userNama;
  final String? userEmail;

  BookingModel({
    this.id,
    required this.kodeBooking,
    required this.userId,
    required this.scheduleId,
    required this.kursi,
    required this.jumlahTiket,
    required this.totalBayar,
    required this.metodeBayar,
    required this.waktuPesan,
    this.movieJudul,
    this.movieGenre,
    this.movieDurasi,
    this.movieRatingUsia,
    this.moviePosterPath,
    this.scheduleStudio,
    this.scheduleTanggal,
    this.scheduleJam,
    this.userNama,
    this.userEmail,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'kode_booking': kodeBooking,
      'user_id': userId,
      'schedule_id': scheduleId,
      'kursi': kursi,
      'jumlah_tiket': jumlahTiket,
      'total_bayar': totalBayar,
      'metode_bayar': metodeBayar,
      'waktu_pesan': waktuPesan,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] as int?,
      kodeBooking: map['kode_booking'] as String? ?? '',
      userId: (map['user_id'] as num?)?.toInt() ?? 0,
      scheduleId: (map['schedule_id'] as num?)?.toInt() ?? 0,
      kursi: map['kursi'] as String? ?? '',
      jumlahTiket: (map['jumlah_tiket'] as num?)?.toInt() ?? 0,
      totalBayar: (map['total_bayar'] as num?)?.toDouble() ?? 0.0,
      metodeBayar: map['metode_bayar'] as String? ?? '',
      waktuPesan: map['waktu_pesan'] as String? ?? '',
      movieJudul: map['movie_judul'] as String?,
      movieGenre: map['movie_genre'] as String?,
      movieDurasi: (map['movie_durasi'] as num?)?.toInt(),
      movieRatingUsia: map['movie_rating_usia'] as String?,
      moviePosterPath: map['movie_poster_path'] as String?,
      scheduleStudio: map['schedule_studio'] as String?,
      scheduleTanggal: map['schedule_tanggal'] as String?,
      scheduleJam: map['schedule_jam'] as String?,
      userNama: map['user_nama'] as String?,
      userEmail: map['user_email'] as String?,
    );
  }

  BookingModel copyWith({
    int? id,
    String? kodeBooking,
    int? userId,
    int? scheduleId,
    String? kursi,
    int? jumlahTiket,
    double? totalBayar,
    String? metodeBayar,
    String? waktuPesan,
    String? movieJudul,
    String? movieGenre,
    int? movieDurasi,
    String? movieRatingUsia,
    String? moviePosterPath,
    String? scheduleStudio,
    String? scheduleTanggal,
    String? scheduleJam,
    String? userNama,
    String? userEmail,
  }) {
    return BookingModel(
      id: id ?? this.id,
      kodeBooking: kodeBooking ?? this.kodeBooking,
      userId: userId ?? this.userId,
      scheduleId: scheduleId ?? this.scheduleId,
      kursi: kursi ?? this.kursi,
      jumlahTiket: jumlahTiket ?? this.jumlahTiket,
      totalBayar: totalBayar ?? this.totalBayar,
      metodeBayar: metodeBayar ?? this.metodeBayar,
      waktuPesan: waktuPesan ?? this.waktuPesan,
      movieJudul: movieJudul ?? this.movieJudul,
      movieGenre: movieGenre ?? this.movieGenre,
      movieDurasi: movieDurasi ?? this.movieDurasi,
      movieRatingUsia: movieRatingUsia ?? this.movieRatingUsia,
      moviePosterPath: moviePosterPath ?? this.moviePosterPath,
      scheduleStudio: scheduleStudio ?? this.scheduleStudio,
      scheduleTanggal: scheduleTanggal ?? this.scheduleTanggal,
      scheduleJam: scheduleJam ?? this.scheduleJam,
      userNama: userNama ?? this.userNama,
      userEmail: userEmail ?? this.userEmail,
    );
  }
}
