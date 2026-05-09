import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/jadwal.dart';

class StorageService {
  static const String _namaKey = 'nama_mahasiswa';
  static const String _jadwalKey = 'daftar_jadwal';

  Future<String?> getNamaMahasiswa() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = prefs.getString(_namaKey)?.trim();
    return nama == null || nama.isEmpty ? null : nama;
  }

  Future<void> saveNamaMahasiswa(String nama) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_namaKey, nama.trim());
  }

  Future<List<Jadwal>> getJadwalList() async {
    final prefs = await SharedPreferences.getInstance();
    final rawValue = prefs.getString(_jadwalKey);
    if (rawValue == null || rawValue.isEmpty) {
      return <Jadwal>[];
    }

    try {
      final decoded = jsonDecode(rawValue);
      if (decoded is! List) {
        return <Jadwal>[];
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Jadwal.fromJson)
          .where((jadwal) => jadwal.id.isNotEmpty)
          .toList();
    } catch (_) {
      return <Jadwal>[];
    }
  }

  Future<void> saveJadwalList(List<Jadwal> daftarJadwal) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      daftarJadwal.map((jadwal) => jadwal.toJson()).toList(),
    );
    await prefs.setString(_jadwalKey, encoded);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_namaKey);
  }
}
