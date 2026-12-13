class ScheduleModel {
  final int? id;
  final int movieId;
  final String studio;
  final String tanggal; // YYYY-MM-DD
  final String jam; // HH:mm

  ScheduleModel({
    this.id,
    required this.movieId,
    required this.studio,
    required this.tanggal,
    required this.jam,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'movie_id': movieId,
      'studio': studio,
      'tanggal': tanggal,
      'jam': jam,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as int?,
      movieId: (map['movie_id'] as num?)?.toInt() ?? 0,
      studio: map['studio'] as String? ?? '',
      tanggal: map['tanggal'] as String? ?? '',
      jam: map['jam'] as String? ?? '',
    );
  }

  ScheduleModel copyWith({
    int? id,
    int? movieId,
    String? studio,
    String? tanggal,
    String? jam,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      movieId: movieId ?? this.movieId,
      studio: studio ?? this.studio,
      tanggal: tanggal ?? this.tanggal,
      jam: jam ?? this.jam,
    );
  }
}
