class Jadwal {
  const Jadwal({
    required this.id,
    required this.mataKuliah,
    required this.hari,
    required this.tanggal,
    required this.jam,
    required this.ruangan,
    required this.dosen,
    this.pengingatAktif = false,
    this.menitSebelumPengingat = 15,
  });

  final String id;
  final String mataKuliah;
  final String hari;
  final String tanggal;
  final String jam;
  final String ruangan;
  final String dosen;
  final bool pengingatAktif;
  final int menitSebelumPengingat;

  Jadwal copyWith({
    String? id,
    String? mataKuliah,
    String? hari,
    String? tanggal,
    String? jam,
    String? ruangan,
    String? dosen,
    bool? pengingatAktif,
    int? menitSebelumPengingat,
  }) {
    return Jadwal(
      id: id ?? this.id,
      mataKuliah: mataKuliah ?? this.mataKuliah,
      hari: hari ?? this.hari,
      tanggal: tanggal ?? this.tanggal,
      jam: jam ?? this.jam,
      ruangan: ruangan ?? this.ruangan,
      dosen: dosen ?? this.dosen,
      pengingatAktif: pengingatAktif ?? this.pengingatAktif,
      menitSebelumPengingat:
          menitSebelumPengingat ?? this.menitSebelumPengingat,
    );
  }

  factory Jadwal.fromJson(Map<String, dynamic> json) {
    final tanggalJson = json['tanggal'] as String?;
    final menitPengingat = json['menitSebelumPengingat'] as int?;
    final tanggal = tanggalJson == null || tanggalJson.isEmpty
        ? _todayIsoDate()
        : tanggalJson;
    final jam = json['jam'] as String? ?? '';
    final legacyJamPengingat = json['jamPengingat'] as String?;
    return Jadwal(
      id: json['id'] as String? ?? '',
      mataKuliah: json['mataKuliah'] as String? ?? '',
      hari: json['hari'] as String? ?? '',
      tanggal: tanggal,
      jam: jam,
      ruangan: json['ruangan'] as String? ?? '',
      dosen: json['dosen'] as String? ?? '',
      pengingatAktif: json['pengingatAktif'] as bool? ?? false,
      menitSebelumPengingat:
          menitPengingat ??
          _legacyReminderMinutes(tanggal, jam, legacyJamPengingat) ??
          15,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'mataKuliah': mataKuliah,
      'hari': hari,
      'tanggal': tanggal,
      'jam': jam,
      'ruangan': ruangan,
      'dosen': dosen,
      'pengingatAktif': pengingatAktif,
      'menitSebelumPengingat': menitSebelumPengingat,
    };
  }

  String get tanggalLengkap => formatTanggal(tanggal);

  String get teksPengingat {
    if (!pengingatAktif) {
      return 'Pengingat tidak aktif';
    }
    if (menitSebelumPengingat == 0) {
      return 'Pengingat saat jadwal mulai';
    }
    return 'Pengingat $menitSebelumPengingat menit sebelum jadwal';
  }

  DateTime? get jadwalDateTime {
    return _dateTimeFromParts(tanggal, jam);
  }

  DateTime? get pengingatDateTime {
    final schedule = jadwalDateTime;
    if (schedule == null || !pengingatAktif) {
      return null;
    }

    return schedule.subtract(Duration(minutes: menitSebelumPengingat));
  }

  static String formatTanggal(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length != 3) {
      return isoDate;
    }

    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return isoDate;
    }

    const monthNames = <String>[
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final monthName = month >= 1 && month <= 12 ? monthNames[month - 1] : '';
    return '$day $monthName $year';
  }

  static String dateToIso(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static DateTime parseIsoDate(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    return parsed ?? DateTime.now();
  }

  static int? _legacyReminderMinutes(
    String tanggal,
    String jam,
    String? jamPengingat,
  ) {
    if (jamPengingat == null || jamPengingat.isEmpty) {
      return null;
    }

    final schedule = _dateTimeFromParts(tanggal, jam);
    final reminder = _dateTimeFromParts(tanggal, jamPengingat);
    if (schedule == null || reminder == null || reminder.isAfter(schedule)) {
      return null;
    }

    return schedule.difference(reminder).inMinutes;
  }

  static DateTime? _dateTimeFromParts(String tanggal, String jam) {
    final date = DateTime.tryParse(tanggal);
    final parts = jam.split(':');
    if (date == null || parts.length != 2) {
      return null;
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }

    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  static String _todayIsoDate() {
    return dateToIso(DateTime.now());
  }
}
