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
  final TextEditingController _tanggalController = TextEditingController();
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
  DateTime _selectedTanggal = DateTime.now();
  bool _pengingatAktif = false;
  int _selectedMenitPengingat = 15;

  final List<int> _pengingatOptions = const <int>[0, 5, 10, 15, 30, 45, 60];

  bool get _isEdit => widget.jadwal != null;

  @override
  void initState() {
    super.initState();
    final jadwal = widget.jadwal;
    if (jadwal != null) {
      _mataKuliahController.text = jadwal.mataKuliah;
      _selectedHari = _hariOptions.contains(jadwal.hari)
          ? jadwal.hari
          : 'Senin';
      _selectedTanggal = Jadwal.parseIsoDate(jadwal.tanggal);
      _jamController.text = jadwal.jam;
      _pengingatAktif = jadwal.pengingatAktif;
      _selectedMenitPengingat =
          _pengingatOptions.contains(jadwal.menitSebelumPengingat)
          ? jadwal.menitSebelumPengingat
          : 15;
      _ruanganController.text = jadwal.ruangan;
      _dosenController.text = jadwal.dosen;
    }
    _tanggalController.text = Jadwal.formatTanggal(
      Jadwal.dateToIso(_selectedTanggal),
    );
  }

  @override
  void dispose() {
    _mataKuliahController.dispose();
    _jamController.dispose();
    _tanggalController.dispose();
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
      tanggal: Jadwal.dateToIso(_selectedTanggal),
      jam: _jamController.text.trim(),
      ruangan: _ruanganController.text.trim(),
      dosen: _dosenController.text.trim(),
      pengingatAktif: _pengingatAktif,
      menitSebelumPengingat: _pengingatAktif ? _selectedMenitPengingat : 15,
    );

    Navigator.of(context).pop(jadwal);
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    return null;
  }

  Future<void> _pickTanggal() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedTanggal,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      helpText: 'Pilih tanggal kuliah',
    );

    if (picked == null) {
      return;
    }

    setState(() {
      _selectedTanggal = picked;
      _tanggalController.text = Jadwal.formatTanggal(Jadwal.dateToIso(picked));
    });
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final initialTime = _parseTimeOfDay(controller.text) ?? TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: 'Pilih jam',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked == null) {
      return;
    }

    setState(() => controller.text = _formatTime(picked));
  }

  TimeOfDay? _parseTimeOfDay(String value) {
    final parts = value.split(':');
    if (parts.length != 2) {
      return null;
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return null;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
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
      body: _FormBackground(
        child: SafeArea(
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
                  validator: (value) =>
                      _requiredValidator(value, 'Mata kuliah'),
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
                  controller: _tanggalController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    prefixIcon: Icon(Icons.event_rounded),
                    suffixIcon: Icon(Icons.expand_more_rounded),
                  ),
                  validator: (value) => _requiredValidator(value, 'Tanggal'),
                  onTap: _pickTanggal,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _jamController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Jam',
                    hintText: 'Pilih jam kuliah',
                    prefixIcon: Icon(Icons.schedule_rounded),
                    suffixIcon: Icon(Icons.access_time_rounded),
                  ),
                  validator: (value) => _requiredValidator(value, 'Jam'),
                  onTap: () => _pickTime(_jamController),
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
                const SizedBox(height: 14),
                Card(
                  child: SwitchListTile(
                    value: _pengingatAktif,
                    onChanged: (value) {
                      setState(() {
                        _pengingatAktif = value;
                      });
                    },
                    secondary: const Icon(Icons.notifications_active_rounded),
                    title: const Text(
                      'Pengingat alarm',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      _pengingatAktif
                          ? 'Pilih kapan pengingat muncul'
                          : 'Matikan jika tidak perlu pengingat',
                    ),
                  ),
                ),
                if (_pengingatAktif) ...<Widget>[
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: _selectedMenitPengingat,
                    decoration: const InputDecoration(
                      labelText: 'Waktu pengingat',
                      prefixIcon: Icon(Icons.alarm_rounded),
                    ),
                    items: _pengingatOptions
                        .map(
                          (minutes) => DropdownMenuItem<int>(
                            value: minutes,
                            child: Text(
                              minutes == 0
                                  ? 'Saat jadwal mulai'
                                  : '$minutes menit sebelum jadwal',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedMenitPengingat = value);
                      }
                    },
                  ),
                ],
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
      ),
    );
  }
}

class _FormBackground extends StatefulWidget {
  const _FormBackground({required this.child});

  final Widget child;

  @override
  State<_FormBackground> createState() => _FormBackgroundState();
}

class _FormBackgroundState extends State<_FormBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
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
        final progress = _controller.value;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1, -0.8 + progress * 0.4),
              end: Alignment(1, 1 - progress * 0.35),
              colors: const <Color>[
                Color(0xFFF7F8FC),
                Color(0xFFEEF2FF),
                Color(0xFFF5F3FF),
              ],
            ),
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                top: 34 + progress * 18,
                right: -46,
                child: _GlowCircle(
                  size: 150,
                  color: const Color(0xFF4F46E5).withOpacity(0.10),
                ),
              ),
              Positioned(
                bottom: 90 - progress * 22,
                left: -38,
                child: _GlowCircle(
                  size: 118,
                  color: const Color(0xFF7C3AED).withOpacity(0.09),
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

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});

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
