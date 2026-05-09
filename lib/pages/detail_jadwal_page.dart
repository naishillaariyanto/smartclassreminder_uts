import 'package:flutter/material.dart';

import '../models/jadwal.dart';

enum DetailJadwalAction { edit, delete }

class DetailJadwalPage extends StatelessWidget {
  const DetailJadwalPage({required this.jadwal, super.key});

  final Jadwal jadwal;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Jadwal',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit jadwal',
            onPressed: () => Navigator.of(context).pop(DetailJadwalAction.edit),
            icon: const Icon(Icons.edit_rounded),
          ),
          IconButton(
            tooltip: 'Hapus jadwal',
            onPressed: () =>
                Navigator.of(context).pop(DetailJadwalAction.delete),
            icon: const Icon(Icons.delete_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[Color(0xFF4F46E5), Color(0xFF7C3AED)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    jadwal.mataKuliah,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${jadwal.hari}, ${jadwal.tanggalLengkap}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.82),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _DetailTile(
              icon: Icons.calendar_today_rounded,
              label: 'Hari',
              value: jadwal.hari,
            ),
            _DetailTile(
              icon: Icons.event_rounded,
              label: 'Tanggal',
              value: jadwal.tanggalLengkap,
            ),
            _DetailTile(
              icon: Icons.schedule_rounded,
              label: 'Jam',
              value: jadwal.jam,
            ),
            _DetailTile(
              icon: Icons.meeting_room_rounded,
              label: 'Ruangan',
              value: jadwal.ruangan,
            ),
            _DetailTile(
              icon: Icons.badge_rounded,
              label: 'Dosen',
              value: jadwal.dosen,
            ),
            _DetailTile(
              icon: jadwal.pengingatAktif
                  ? Icons.alarm_on_rounded
                  : Icons.alarm_off_rounded,
              label: 'Pengingat alarm',
              value: jadwal.teksPengingat,
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(DetailJadwalAction.edit),
              icon: const Icon(Icons.edit_rounded),
              label: const Text('EDIT JADWAL'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(DetailJadwalAction.delete),
              icon: const Icon(Icons.delete_rounded),
              label: const Text('HAPUS JADWAL'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: const Color(0xFFE5484D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: const Color(0xFF4F46E5)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.52),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1D1E33),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
