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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJadwal();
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

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Jadwal berhasil dihapus')),
    );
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
      body: SafeArea(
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
                      text: '${jadwal.hari}, ${jadwal.jam}',
                    ),
                    const SizedBox(height: 4),
                    _InfoLine(
                      icon: Icons.meeting_room_rounded,
                      text: jadwal.ruangan,
                    ),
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
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Hapus'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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
