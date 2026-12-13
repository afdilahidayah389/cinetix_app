class MovieModel {
  final int? id;
  final String judul;
  final String genre;
  final int durasi; // in minutes
  final String ratingUsia; // 'SU', '13+', '17+'
  final double harga;
  final String? posterPath;
  final String? sinopsis;

  MovieModel({
    this.id,
    required this.judul,
    required this.genre,
    required this.durasi,
    required this.ratingUsia,
    required this.harga,
    this.posterPath,
    this.sinopsis,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'judul': judul,
      'genre': genre,
      'durasi': durasi,
      'rating_usia': ratingUsia,
      'harga': harga,
      'poster_path': posterPath,
      'sinopsis': sinopsis,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory MovieModel.fromMap(Map<String, dynamic> map) {
    return MovieModel(
      id: map['id'] as int?,
      judul: map['judul'] as String? ?? '',
      genre: map['genre'] as String? ?? '',
      durasi: (map['durasi'] as num?)?.toInt() ?? 0,
      ratingUsia: map['rating_usia'] as String? ?? 'SU',
      harga: (map['harga'] as num?)?.toDouble() ?? 0.0,
      posterPath: map['poster_path'] as String?,
      sinopsis: map['sinopsis'] as String?,
    );
  }

  MovieModel copyWith({
    int? id,
    String? judul,
    String? genre,
    int? durasi,
    String? ratingUsia,
    double? harga,
    String? posterPath,
    String? sinopsis,
  }) {
    return MovieModel(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      genre: genre ?? this.genre,
      durasi: durasi ?? this.durasi,
      ratingUsia: ratingUsia ?? this.ratingUsia,
      harga: harga ?? this.harga,
      posterPath: posterPath ?? this.posterPath,
      sinopsis: sinopsis ?? this.sinopsis,
    );
  }
}
