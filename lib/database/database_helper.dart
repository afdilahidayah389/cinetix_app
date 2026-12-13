import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_model.dart';
import '../models/movie_model.dart';
import '../models/schedule_model.dart';
import '../models/booking_model.dart';

typedef DataRow = Map<String, dynamic>;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cinetix.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      return await openDatabase(
        filePath,
        version: 1,
        onConfigure: _onConfigure,
        onCreate: _createDB,
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: _onConfigure,
      onCreate: _createDB,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // 2. Movies table
    await db.execute('''
      CREATE TABLE movies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        genre TEXT NOT NULL,
        durasi INTEGER NOT NULL,
        rating_usia TEXT NOT NULL,
        harga REAL NOT NULL,
        poster_path TEXT,
        sinopsis TEXT
      )
    ''');

    // 3. Schedules table
    await db.execute('''
      CREATE TABLE schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        movie_id INTEGER NOT NULL,
        studio TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        jam TEXT NOT NULL,
        FOREIGN KEY (movie_id) REFERENCES movies (id) ON DELETE CASCADE
      )
    ''');

    // 4. Bookings table
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode_booking TEXT UNIQUE NOT NULL,
        user_id INTEGER NOT NULL,
        schedule_id INTEGER NOT NULL,
        kursi TEXT NOT NULL,
        jumlah_tiket INTEGER NOT NULL,
        total_bayar REAL NOT NULL,
        metode_bayar TEXT NOT NULL,
        waktu_pesan TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (schedule_id) REFERENCES schedules (id)
      )
    ''');

    // Seed Data
    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    // Seed Users
    await db.insert('users', {
      'nama': 'Administrator CineTix',
      'email': 'admin@cinetix.com',
      'password': 'admin123',
      'role': 'admin',
    });

    await db.insert('users', {
      'nama': 'Budi Santoso',
      'email': 'budi@cinetix.com',
      'password': 'user123',
      'role': 'user',
    });

    // Dates for seed schedules
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final tomorrow = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().add(const Duration(days: 1)));

    // Seed Movie 1: Dune: Part Two
    final duneId = await db.insert('movies', {
      'judul': 'Dune: Part Two',
      'genre': 'Sci-Fi',
      'durasi': 166,
      'rating_usia': '13+',
      'harga': 50000.0,
      'poster_path': null,
      'sinopsis': 'Paul Atreides bersatu dengan Chani dan suku Fremen sambil membalas dendam terhadap para konspirator yang menghancurkan keluarganya. Menghadapi pilihan antara cinta dalam hidupnya dan nasib alam semesta, ia berusaha mencegah masa depan mengerikan yang hanya ia yang bisa meramalkannya.',
    });

    // Seed Movie 2: Agak Laen
    final agakLaenId = await db.insert('movies', {
      'judul': 'Agak Laen',
      'genre': 'Comedy',
      'durasi': 119,
      'rating_usia': '13+',
      'harga': 40000.0,
      'poster_path': null,
      'sinopsis': 'Empat sekawan penjaga rumah hantu di pasar malam berusaha mencari uang demi impian masing-masing. Namun sebuah insiden tak terduga menyebabkan seorang pengunjung meninggal di dalam wahana, memaksa mereka menguburnya secara rahasia dan membuat rumah hantu tersebut mendadak viral karena benar-benar seram.',
    });

    // Seed Movie 3: Inside Out 2
    final insideOutId = await db.insert('movies', {
      'judul': 'Inside Out 2',
      'genre': 'Animation',
      'durasi': 96,
      'rating_usia': 'SU',
      'harga': 45000.0,
      'poster_path': null,
      'sinopsis': 'Riley memasuki masa remaja dan markas besar pikirannya mengalami perombakan mendadak untuk memberi ruang bagi sesuatu yang sama sekali tak terduga: Emosi Baru! Joy, Sadness, Anger, Fear, dan Disgust kini harus berhadapan dengan Anxiety dan kawan-kawannya.',
    });

    // Seed Movie 4: Pengabdi Setan 2: Communion
    final pengabdiId = await db.insert('movies', {
      'judul': 'Pengabdi Setan 2: Communion',
      'genre': 'Horror',
      'durasi': 119,
      'rating_usia': '17+',
      'harga': 45000.0,
      'poster_path': null,
      'sinopsis': 'Beberapa tahun setelah berhasil menyelamatkan diri dari kejadian mengerikan yang membuat mereka kehilangan ibu dan si bungsu, Rini dan adik-adiknya kini tinggal di sebuah rumah susun di Jakarta. Mereka mengira hidup di tempat ramai akan aman, sampai mereka menyadari siapa tetangga mereka sebenarnya.',
    });

    // Seed Schedules (2 per movie: today & tomorrow)
    await db.insert('schedules', {
      'movie_id': duneId,
      'studio': 'Studio 1 (IMAX)',
      'tanggal': today,
      'jam': '13:00',
    });
    await db.insert('schedules', {
      'movie_id': duneId,
      'studio': 'Studio 1 (IMAX)',
      'tanggal': tomorrow,
      'jam': '16:30',
    });

    await db.insert('schedules', {
      'movie_id': agakLaenId,
      'studio': 'Studio 2',
      'tanggal': today,
      'jam': '14:15',
    });
    await db.insert('schedules', {
      'movie_id': agakLaenId,
      'studio': 'Studio 2',
      'tanggal': tomorrow,
      'jam': '18:45',
    });

    await db.insert('schedules', {
      'movie_id': insideOutId,
      'studio': 'Studio 3',
      'tanggal': today,
      'jam': '12:30',
    });
    await db.insert('schedules', {
      'movie_id': insideOutId,
      'studio': 'Premiere',
      'tanggal': tomorrow,
      'jam': '15:00',
    });

    await db.insert('schedules', {
      'movie_id': pengabdiId,
      'studio': 'Studio 2',
      'tanggal': today,
      'jam': '19:30',
    });
    await db.insert('schedules', {
      'movie_id': pengabdiId,
      'studio': 'Studio 1 (IMAX)',
      'tanggal': tomorrow,
      'jam': '21:15',
    });
  }

  // ================= USERS CRUD =================
  Future<UserModel?> loginUser(String email, String password) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'LOWER(email) = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
      limit: 1,
    );
    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }
    return null;
  }

  Future<int> registerUser(UserModel user) async {
    final db = await database;
    final check = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [user.email.trim().toLowerCase()],
      limit: 1,
    );
    if (check.isNotEmpty) {
      throw Exception('Email sudah terdaftar. Silakan gunakan email lain.');
    }
    return await db.insert('users', {
      ...user.toMap(),
      'email': user.email.trim().toLowerCase(),
    });
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (res.isNotEmpty) {
      return UserModel.fromMap(res.first);
    }
    return null;
  }

  // ================= MOVIES CRUD =================
  Future<List<MovieModel>> getAllMovies() async {
    final db = await database;
    final res = await db.query('movies', orderBy: 'id DESC');
    return res.map((e) => MovieModel.fromMap(e)).toList();
  }

  Future<MovieModel?> getMovieById(int id) async {
    final db = await database;
    final res = await db.query(
      'movies',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (res.isNotEmpty) {
      return MovieModel.fromMap(res.first);
    }
    return null;
  }

  Future<int> insertMovie(MovieModel movie) async {
    final db = await database;
    return await db.insert('movies', movie.toMap());
  }

  Future<int> updateMovie(MovieModel movie) async {
    final db = await database;
    return await db.update(
      'movies',
      movie.toMap(),
      where: 'id = ?',
      whereArgs: [movie.id],
    );
  }

  Future<int> deleteMovie(int id) async {
    final db = await database;
    return await db.delete('movies', where: 'id = ?', whereArgs: [id]);
  }

  // ================= SCHEDULES CRUD =================
  Future<List<ScheduleModel>> getSchedulesByMovie(int movieId) async {
    final db = await database;
    final res = await db.query(
      'schedules',
      where: 'movie_id = ?',
      whereArgs: [movieId],
      orderBy: 'tanggal ASC, jam ASC',
    );
    return res.map((e) => ScheduleModel.fromMap(e)).toList();
  }

  Future<ScheduleModel?> getScheduleById(int id) async {
    final db = await database;
    final res = await db.query(
      'schedules',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (res.isNotEmpty) {
      return ScheduleModel.fromMap(res.first);
    }
    return null;
  }

  Future<int> insertSchedule(ScheduleModel schedule) async {
    final db = await database;
    return await db.insert('schedules', schedule.toMap());
  }

  Future<int> deleteSchedule(int id) async {
    final db = await database;
    return await db.delete('schedules', where: 'id = ?', whereArgs: [id]);
  }

  // ================= BOOKINGS & SEATS =================
  Future<List<String>> getBookedSeats(int scheduleId) async {
    final db = await database;
    final res = await db.query(
      'bookings',
      columns: ['kursi'],
      where: 'schedule_id = ?',
      whereArgs: [scheduleId],
    );

    final bookedSeats = <String>[];
    for (final row in res) {
      final kursiStr = row['kursi'] as String? ?? '';
      final split = kursiStr
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty);
      bookedSeats.addAll(split);
    }
    return bookedSeats;
  }

  Future<int> insertBooking(BookingModel booking) async {
    final db = await database;
    return await db.insert('bookings', booking.toMap());
  }

  Future<List<BookingModel>> getBookingsByUser(int userId) async {
    final db = await database;
    final res = await db.rawQuery(
      '''
      SELECT 
        b.*,
        m.judul AS movie_judul,
        m.genre AS movie_genre,
        m.durasi AS movie_durasi,
        m.rating_usia AS movie_rating_usia,
        m.poster_path AS movie_poster_path,
        s.studio AS schedule_studio,
        s.tanggal AS schedule_tanggal,
        s.jam AS schedule_jam,
        u.nama AS user_nama,
        u.email AS user_email
      FROM bookings b
      JOIN schedules s ON b.schedule_id = s.id
      JOIN movies m ON s.movie_id = m.id
      JOIN users u ON b.user_id = u.id
      WHERE b.user_id = ?
      ORDER BY b.id DESC
    ''',
      [userId],
    );

    return res.map((e) => BookingModel.fromMap(e)).toList();
  }

  Future<List<BookingModel>> getAllBookings() async {
    final db = await database;
    final res = await db.rawQuery('''
      SELECT 
        b.*,
        m.judul AS movie_judul,
        m.genre AS movie_genre,
        m.durasi AS movie_durasi,
        m.rating_usia AS movie_rating_usia,
        m.poster_path AS movie_poster_path,
        s.studio AS schedule_studio,
        s.tanggal AS schedule_tanggal,
        s.jam AS schedule_jam,
        u.nama AS user_nama,
        u.email AS user_email
      FROM bookings b
      JOIN schedules s ON b.schedule_id = s.id
      JOIN movies m ON s.movie_id = m.id
      JOIN users u ON b.user_id = u.id
      ORDER BY b.id DESC
    ''');

    return res.map((e) => BookingModel.fromMap(e)).toList();
  }

  // ================= ADMIN STATS & ANALYTICS =================
  Future<DataRow> getAdminStats() async {
    final db = await database;
    final res = await db.rawQuery('''
      SELECT 
        COALESCE(SUM(total_bayar), 0) AS total_omzet,
        COALESCE(SUM(jumlah_tiket), 0) AS total_tiket,
        COUNT(id) AS total_transaksi
      FROM bookings
    ''');

    if (res.isNotEmpty) {
      return {
        'totalOmzet': (res.first['total_omzet'] as num?)?.toDouble() ?? 0.0,
        'totalTiket': (res.first['total_tiket'] as num?)?.toInt() ?? 0,
        'totalTransaksi': (res.first['total_transaksi'] as num?)?.toInt() ?? 0,
      };
    }
    return {'totalOmzet': 0.0, 'totalTiket': 0, 'totalTransaksi': 0};
  }

  Future<List<DataRow>> getTopMovies({int limit = 5}) async {
    final db = await database;
    final res = await db.rawQuery(
      '''
      SELECT 
        m.id,
        m.judul,
        m.genre,
        m.poster_path,
        COALESCE(SUM(b.jumlah_tiket), 0) AS total_tiket,
        COALESCE(SUM(b.total_bayar), 0) AS total_pendapatan
      FROM movies m
      LEFT JOIN schedules s ON m.id = s.movie_id
      LEFT JOIN bookings b ON s.id = b.schedule_id
      GROUP BY m.id
      ORDER BY total_tiket DESC, total_pendapatan DESC
      LIMIT ?
    ''',
      [limit],
    );

    return res
        .map(
          (row) => <String, dynamic>{
            'id': row['id'],
            'judul': row['judul'] as String? ?? '',
            'genre': row['genre'] as String? ?? '',
            'poster_path': row['poster_path'] as String?,
            'total_tiket': (row['total_tiket'] as num?)?.toInt() ?? 0,
            'total_pendapatan':
                (row['total_pendapatan'] as num?)?.toDouble() ?? 0.0,
          },
        )
        .toList();
  }
}
