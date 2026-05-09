import 'package:flutter/material.dart';

import '../models/jadwal.dart';

class TambahJadwalPage extends StatefulWidget {
  const TambahJadwalPage({this.jadwal, super.key});

  final Jadwal? jadwal;

  @override
  State<TambahJadwalPage> createState() => _TambahJadwalPageState();
}

class _TambahJadwalPageState extends State<TambahJadwalPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _mataKuliahController = TextEditingController();
  final TextEditingController _jamController = TextEditingController();
  final TextEditingController _ruanganController = TextEditingController();
  final TextEditingController _dosenController = TextEditingController();

  final List<String> _hariOptions = const <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  String _selectedHari = 'Senin';

  bool get _isEdit => widget.jadwal != null;

  @override
  void initState() {
    super.initState();
    final jadwal = widget.jadwal;
    if (jadwal != null) {
      _mataKuliahController.text = jadwal.mataKuliah;
      _selectedHari = _hariOptions.contains(jadwal.hari) ? jadwal.hari : 'Senin';
      _jamController.text = jadwal.jam;
      _ruanganController.text = jadwal.ruangan;
      _dosenController.text = jadwal.dosen;
    }
  }

  @override
  void dispose() {
    _mataKuliahController.dispose();
    _jamController.dispose();
    _ruanganController.dispose();
    _dosenController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final oldJadwal = widget.jadwal;
    final jadwal = Jadwal(
      id: oldJadwal?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      mataKuliah: _mataKuliahController.text.trim(),
      hari: _selectedHari,
      jam: _jamController.text.trim(),
      ruangan: _ruanganController.text.trim(),
      dosen: _dosenController.text.trim(),
    );

    Navigator.of(context).pop(jadwal);
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Jadwal' : 'Tambah Jadwal',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
            children: <Widget>[
              TextFormField(
                controller: _mataKuliahController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Mata kuliah',
                  prefixIcon: Icon(Icons.menu_book_rounded),
                ),
                validator: (value) => _requiredValidator(value, 'Mata kuliah'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedHari,
                decoration: const InputDecoration(
                  labelText: 'Hari',
                  prefixIcon: Icon(Icons.calendar_today_rounded),
                ),
                items: _hariOptions
                    .map(
                      (hari) => DropdownMenuItem<String>(
                        value: hari,
                        child: Text(hari),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedHari = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _jamController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Jam',
                  hintText: 'Contoh: 08.00 - 09.40',
                  prefixIcon: Icon(Icons.schedule_rounded),
                ),
                validator: (value) => _requiredValidator(value, 'Jam'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _ruanganController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Ruangan',
                  prefixIcon: Icon(Icons.meeting_room_rounded),
                ),
                validator: (value) => _requiredValidator(value, 'Ruangan'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dosenController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Dosen',
                  prefixIcon: Icon(Icons.badge_rounded),
                ),
                validator: (value) => _requiredValidator(value, 'Dosen'),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded),
                label: Text(_isEdit ? 'SIMPAN PERUBAHAN' : 'SIMPAN JADWAL'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
