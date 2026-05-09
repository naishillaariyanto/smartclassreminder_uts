class Jadwal {
  const Jadwal({
    required this.id,
    required this.mataKuliah,
    required this.hari,
    required this.jam,
    required this.ruangan,
    required this.dosen,
  });

  final String id;
  final String mataKuliah;
  final String hari;
  final String jam;
  final String ruangan;
  final String dosen;

  Jadwal copyWith({
    String? id,
    String? mataKuliah,
    String? hari,
    String? jam,
    String? ruangan,
    String? dosen,
  }) {
    return Jadwal(
      id: id ?? this.id,
      mataKuliah: mataKuliah ?? this.mataKuliah,
      hari: hari ?? this.hari,
      jam: jam ?? this.jam,
      ruangan: ruangan ?? this.ruangan,
      dosen: dosen ?? this.dosen,
    );
  }

  factory Jadwal.fromJson(Map<String, dynamic> json) {
    return Jadwal(
      id: json['id'] as String? ?? '',
      mataKuliah: json['mataKuliah'] as String? ?? '',
      hari: json['hari'] as String? ?? '',
      jam: json['jam'] as String? ?? '',
      ruangan: json['ruangan'] as String? ?? '',
      dosen: json['dosen'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'mataKuliah': mataKuliah,
      'hari': hari,
      'jam': jam,
      'ruangan': ruangan,
      'dosen': dosen,
    };
  }
}
