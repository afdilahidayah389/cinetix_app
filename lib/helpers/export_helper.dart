import 'package:intl/intl.dart';

import '../models/booking_model.dart';
import 'export_file_io.dart' if (dart.library.html) 'export_file_web.dart';

class ExportHelper {
  /// Menyimpan laporan transaksi ke folder Download (Android/Desktop)
  /// atau otomatis mengunduh file CSV di browser (Chrome/Web).
  static Future<String> exportBookingsToCsv(List<BookingModel> bookings) async {
    final buffer = StringBuffer();

    // CSV Header
    buffer.writeln(
      'No,Kode Booking,Waktu Pesan,Nama Penonton,Email,Film,Studio,Tanggal Tayang,Jam Tayang,Kursi,Jumlah Tiket,Total Bayar (Rp),Metode Bayar',
    );

    for (var i = 0; i < bookings.length; i++) {
      final b = bookings[i];
      final row = [
        '${i + 1}',
        _escapeCsv(b.kodeBooking),
        _escapeCsv(b.waktuPesan),
        _escapeCsv(b.userNama ?? '-'),
        _escapeCsv(b.userEmail ?? '-'),
        _escapeCsv(b.movieJudul ?? '-'),
        _escapeCsv(b.scheduleStudio ?? '-'),
        _escapeCsv(b.scheduleTanggal ?? '-'),
        _escapeCsv(b.scheduleJam ?? '-'),
        _escapeCsv(b.kursi),
        '${b.jumlahTiket}',
        b.totalBayar.toStringAsFixed(0),
        _escapeCsv(b.metodeBayar),
      ];
      buffer.writeln(row.join(','));
    }

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'CineTix_Laporan_Transaksi_$timestamp.csv';
    final csvContent = buffer.toString();

    return await saveCsvFile(fileName, csvContent);
  }

  static String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
