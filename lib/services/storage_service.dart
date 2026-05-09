import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/jadwal.dart';

class StorageService {
  static const String _namaKey = 'scr_nama_mahasiswa';
  static const String _jadwalKey = 'scr_daftar_jadwal';
  static const String _legacyNamaKey = 'nama_mahasiswa';
  static const String _legacyJadwalKey = 'daftar_jadwal';

  Future<String?> getNamaMahasiswa() async {
    final prefs = await SharedPreferences.getInstance();
    final nama = _safeGetString(prefs, _namaKey)?.trim();
    if (nama != null && nama.isNotEmpty) {
      return nama;
    }

    final legacyNama = _safeGetString(prefs, _legacyNamaKey)?.trim();
    if (legacyNama != null && legacyNama.isNotEmpty) {
      await saveNamaMahasiswa(legacyNama);
      return legacyNama;
    }

    return nama == null || nama.isEmpty ? null : nama;
  }

  Future<void> saveNamaMahasiswa(String nama) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_namaKey, nama.trim());
  }

  Future<List<Jadwal>> getJadwalList() async {
    final prefs = await SharedPreferences.getInstance();
    final rawValue =
        _safeGetString(prefs, _jadwalKey) ??
        _safeGetString(prefs, _legacyJadwalKey);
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
    await prefs.remove(_legacyNamaKey);
  }

  String? _safeGetString(SharedPreferences prefs, String key) {
    try {
      return prefs.getString(key);
    } catch (_) {
      prefs.remove(key);
      return null;
    }
  }
}
