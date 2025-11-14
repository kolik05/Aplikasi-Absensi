import 'dart:convert';
import '../models/attendance.dart';

class LocalStorageService {
  static final List<Map<String, dynamic>> _inMemoryData = [];

  /// Simpan data absensi ke memori (dan log untuk debugging)
  static Future<void> saveAttendance(Attendance attendance) async {
    try {
      _inMemoryData.add(attendance.toJson());
      // Log ke console untuk debugging
      print('✓ Data absensi tersimpan ke memori:');
      print('  - Nama: ${attendance.nama}');
      print('  - NIM: ${attendance.nim}');
      print('  - Kelas: ${attendance.kelas}');
      print('  - Jenis Kelamin: ${attendance.jenisKelamin}');
      print('  - Device: ${attendance.device}');
      print('Total records: ${_inMemoryData.length}');
    } catch (e) {
      throw Exception('Gagal menyimpan data: $e');
    }
  }

  /// Muat semua data absensi yang tersimpan
  static Future<List<Attendance>> loadAttendance() async {
    try {
      return _inMemoryData
          .map((item) => Attendance(
                nama: item['nama'] ?? '',
                nim: item['nim'] ?? '',
                kelas: item['kelas'] ?? '',
                jenisKelamin: item['jenis_kelamin'] ?? '',
                device: item['device'] ?? '',
              ))
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat data: $e');
    }
  }

  /// Get all stored data as JSON string (untuk keperluan debugging/export)
  static String getAllAsJson() {
    return jsonEncode(_inMemoryData);
  }

  /// Bersihkan semua data
  static void clearAll() {
    _inMemoryData.clear();
    print('✓ Semua data telah dihapus');
  }
}
