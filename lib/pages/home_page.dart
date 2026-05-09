import 'dart:async';

import 'package:flutter/material.dart';

import '../models/jadwal.dart';
import '../services/storage_service.dart';
import 'detail_jadwal_page.dart';
import 'login_page.dart';
import 'tambah_jadwal_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({required this.nama, super.key});

  final String nama;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final StorageService _storageService = StorageService();
  List<Jadwal> _daftarJadwal = <Jadwal>[];
  final Set<String> _shownReminderKeys = <String>{};
  Timer? _reminderTimer;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJadwal();
    _reminderTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _checkReminderAlarm(),
    );
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadJadwal() async {
    final jadwal = await _storageService.getJadwalList();
    if (!mounted) {
      return;
    }

    setState(() {
      _daftarJadwal = jadwal;
      _isLoading = false;
    });
    _checkReminderAlarm();
  }

  Future<void> _saveList(List<Jadwal> newList) async {
    setState(() => _daftarJadwal = newList);
    await _storageService.saveJadwalList(newList);
  }

  Future<void> _openForm({Jadwal? jadwal}) async {
    final result = await Navigator.of(context).push<Jadwal>(
      MaterialPageRoute<Jadwal>(
        builder: (_) => TambahJadwalPage(jadwal: jadwal),
      ),
    );

    if (result == null) {
      return;
    }

    final isEdit = jadwal != null;
    final updatedList = List<Jadwal>.from(_daftarJadwal);
    if (isEdit) {
      final index = updatedList.indexWhere((item) => item.id == result.id);
      if (index != -1) {
        updatedList[index] = result;
      }
    } else {
      updatedList.add(result);
    }
    await _saveList(updatedList);
  }

  Future<void> _openDetail(Jadwal jadwal) async {
    final result = await Navigator.of(context).push<DetailJadwalAction>(
      MaterialPageRoute<DetailJadwalAction>(
        builder: (_) => DetailJadwalPage(jadwal: jadwal),
      ),
    );

    if (result == DetailJadwalAction.edit) {
      await _openForm(jadwal: jadwal);
    } else if (result == DetailJadwalAction.delete) {
      await _confirmDelete(jadwal);
    }
  }

  Future<void> _confirmDelete(Jadwal jadwal) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus jadwal?'),
          content: Text('Jadwal ${jadwal.mataKuliah} akan dihapus permanen.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('BATAL'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('HAPUS'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    final updatedList = _daftarJadwal
        .where((item) => item.id != jadwal.id)
        .toList(growable: false);
    await _saveList(updatedList);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Jadwal berhasil dihapus')));
  }

  Future<void> _logout() async {
    await _storageService.logout();
    if (!mounted) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _checkReminderAlarm() {
    if (!mounted || _daftarJadwal.isEmpty) {
      return;
    }

    final now = DateTime.now();
    final currentMinute = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );

    for (final jadwal in _daftarJadwal) {
      final reminderTime = jadwal.pengingatDateTime;
      if (reminderTime == null || reminderTime != currentMinute) {
        continue;
      }

      final reminderKey =
          '${jadwal.id}-${Jadwal.dateToIso(currentMinute)}-${currentMinute.hour}:${currentMinute.minute}';
      if (_shownReminderKeys.contains(reminderKey)) {
        continue;
      }

      _shownReminderKeys.add(reminderKey);
      showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            icon: const Icon(Icons.alarm_rounded),
            title: const Text('Pengingat kelas'),
            content: Text(
              '${jadwal.mataKuliah} dimulai pukul ${jadwal.jam} di ${jadwal.ruangan}.',
            ),
            actions: <Widget>[
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
      break;
    }
  }

  List<Jadwal> get _jadwalHariIni {
    final today = Jadwal.dateToIso(DateTime.now());
    return _daftarJadwal
        .where((jadwal) => jadwal.tanggal == today)
        .toList(growable: false);
  }

  Jadwal? get _jadwalTerdekat {
    final now = DateTime.now();
    final upcoming = _daftarJadwal.where((jadwal) {
      final schedule = jadwal.jadwalDateTime;
      return schedule != null && !schedule.isBefore(now);
    }).toList()..sort((a, b) => a.jadwalDateTime!.compareTo(b.jadwalDateTime!));

    return upcoming.isEmpty ? null : upcoming.first;
  }

  int get _totalPengingatAktif {
    return _daftarJadwal.where((jadwal) => jadwal.pengingatAktif).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _HomeDrawer(nama: widget.nama, onLogout: _logout),
      appBar: AppBar(
        title: const Text(
          'Smart Class Reminder',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: _AnimatedHomeBackground(
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadJadwal,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: <Widget>[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                          child: _GreetingCard(
                            nama: widget.nama,
                            totalJadwal: _daftarJadwal.length,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                          child: _DashboardSummary(
                            jadwalHariIni: _jadwalHariIni.length,
                            totalPengingatAktif: _totalPengingatAktif,
                            jadwalTerdekat: _jadwalTerdekat,
                          ),
                        ),
                      ),
                      if (_daftarJadwal.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyState(),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                          sliver: SliverList.separated(
                            itemCount: _daftarJadwal.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final jadwal = _daftarJadwal[index];
                              return _JadwalCard(
                                jadwal: jadwal,
                                onTap: () => _openDetail(jadwal),
                                onEdit: () => _openForm(jadwal: jadwal),
                                onDelete: () => _confirmDelete(jadwal),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _HomeDrawer extends StatelessWidget {
  const _HomeDrawer({required this.nama, required this.onLogout});

  final String nama;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFF4F46E5), Color(0xFF7C3AED)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withOpacity(0.18),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    nama,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Mahasiswa',
                    style: TextStyle(color: Colors.white.withOpacity(0.76)),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_rounded),
              title: const Text('Beranda'),
              onTap: () => Navigator.of(context).pop(),
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Logout'),
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({required this.nama, required this.totalJadwal});

  final String nama;
  final int totalJadwal;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF4F46E5), Color(0xFF7C3AED)],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF4F46E5).withOpacity(0.22),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Halo, $nama',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            totalJadwal == 0
                ? 'Belum ada jadwal kuliah tersimpan.'
                : '$totalJadwal jadwal kuliah tersimpan.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardSummary extends StatelessWidget {
  const _DashboardSummary({
    required this.jadwalHariIni,
    required this.totalPengingatAktif,
    required this.jadwalTerdekat,
  });

  final int jadwalHariIni;
  final int totalPengingatAktif;
  final Jadwal? jadwalTerdekat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _StatTile(
                icon: Icons.today_rounded,
                label: 'Hari ini',
                value: jadwalHariIni.toString(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.notifications_active_rounded,
                label: 'Pengingat',
                value: totalPengingatAktif.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.upcoming_rounded,
                    color: Color(0xFF6D28D9),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Jadwal terdekat',
                        style: TextStyle(
                          color: Colors.black.withOpacity(0.54),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        jadwalTerdekat?.mataKuliah ?? 'Belum ada jadwal aktif',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF1D1E33),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      if (jadwalTerdekat != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          '${jadwalTerdekat!.hari}, ${jadwalTerdekat!.tanggalLengkap} • ${jadwalTerdekat!.jam}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.black.withOpacity(0.56),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: const Color(0xFF4F46E5), size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF1D1E33),
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.black.withOpacity(0.52),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JadwalCard extends StatelessWidget {
  const _JadwalCard({
    required this.jadwal,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Jadwal jadwal;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xFF4F46E5),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      jadwal.mataKuliah,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1D1E33),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _InfoLine(
                      icon: Icons.schedule_rounded,
                      text: '${jadwal.hari}, ${jadwal.tanggalLengkap}',
                    ),
                    const SizedBox(height: 4),
                    _InfoLine(
                      icon: Icons.access_time_rounded,
                      text: jadwal.jam,
                    ),
                    const SizedBox(height: 4),
                    _InfoLine(
                      icon: Icons.meeting_room_rounded,
                      text: jadwal.ruangan,
                    ),
                    if (jadwal.pengingatAktif) ...<Widget>[
                      const SizedBox(height: 4),
                      _InfoLine(
                        icon: Icons.alarm_rounded,
                        text: jadwal.teksPengingat,
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Menu jadwal',
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
                  PopupMenuItem<String>(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedHomeBackground extends StatefulWidget {
  const _AnimatedHomeBackground({required this.child});

  final Widget child;

  @override
  State<_AnimatedHomeBackground> createState() =>
      _AnimatedHomeBackgroundState();
}

class _AnimatedHomeBackgroundState extends State<_AnimatedHomeBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = _controller.value;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1, -1 + value * 0.2),
              end: Alignment(1, 1 - value * 0.28),
              colors: const <Color>[
                Color(0xFFF8FAFC),
                Color(0xFFEEF2FF),
                Color(0xFFF5F3FF),
              ],
            ),
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                top: 130 + value * 20,
                right: -64,
                child: _HomeGlow(
                  size: 170,
                  color: const Color(0xFF4F46E5).withOpacity(0.08),
                ),
              ),
              Positioned(
                bottom: 56 - value * 18,
                left: -48,
                child: _HomeGlow(
                  size: 130,
                  color: const Color(0xFF7C3AED).withOpacity(0.08),
                ),
              ),
              child ?? const SizedBox.shrink(),
            ],
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _HomeGlow extends StatelessWidget {
  const _HomeGlow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 17, color: Colors.black.withOpacity(0.46)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.black.withOpacity(0.58),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.event_note_rounded,
              color: Color(0xFF4F46E5),
              size: 44,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum ada jadwal',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1D1E33),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tekan tombol Tambah untuk menyimpan jadwal kuliah pertama.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black.withOpacity(0.56),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
