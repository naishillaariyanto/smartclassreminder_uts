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
    this.jamPengingat = '',
  });

  final String id;
  final String mataKuliah;
  final String hari;
  final String tanggal;
  final String jam;
  final String ruangan;
  final String dosen;
  final bool pengingatAktif;
  final String jamPengingat;

  Jadwal copyWith({
    String? id,
    String? mataKuliah,
    String? hari,
    String? tanggal,
    String? jam,
    String? ruangan,
    String? dosen,
    bool? pengingatAktif,
    String? jamPengingat,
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
      jamPengingat: jamPengingat ?? this.jamPengingat,
    );
  }

  factory Jadwal.fromJson(Map<String, dynamic> json) {
    final tanggalJson = json['tanggal'] as String?;
    return Jadwal(
      id: json['id'] as String? ?? '',
      mataKuliah: json['mataKuliah'] as String? ?? '',
      hari: json['hari'] as String? ?? '',
      tanggal: tanggalJson == null || tanggalJson.isEmpty
          ? _todayIsoDate()
          : tanggalJson,
      jam: json['jam'] as String? ?? '',
      ruangan: json['ruangan'] as String? ?? '',
      dosen: json['dosen'] as String? ?? '',
      pengingatAktif: json['pengingatAktif'] as bool? ?? false,
      jamPengingat: json['jamPengingat'] as String? ?? '',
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
      'jamPengingat': jamPengingat,
    };
  }

  String get tanggalLengkap => formatTanggal(tanggal);

  String get teksPengingat {
    if (!pengingatAktif) {
      return 'Pengingat tidak aktif';
    }
    if (jamPengingat.isEmpty) {
      return 'Pengingat aktif';
    }
    return 'Pengingat pukul $jamPengingat';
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

  static String _todayIsoDate() {
    return dateToIso(DateTime.now());
  }
}
