class Kos {
  static const List<String> daftarTipeKos = ['Putra', 'Putri', 'Campur'];
  static const List<String> daftarFasilitas = [
    'WiFi',
    'AC',
    'KM Dalam',
    'Parkir',
    'Dapur',
  ];

  final String id;
  final String ownerId;
  final String nama;
  final String area;
  final String alamat;
  final int harga;
  final String tipeKos;
  final List<String> fasilitas;
  final String deskripsi;
  final int kamarTersedia;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Kos({
    required this.id,
    required this.ownerId,
    required this.nama,
    required this.area,
    required this.alamat,
    required this.harga,
    required this.tipeKos,
    required this.fasilitas,
    required this.deskripsi,
    required this.kamarTersedia,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPenuh => kamarTersedia == 0;

  String get statusKamarLabel =>
      isPenuh ? 'Penuh' : '$kamarTersedia kamar tersedia';

  factory Kos.fromJson(Map<String, dynamic> json) {
    final rawFasilitas = json['fasilitas'];
    final fasilitasList = rawFasilitas is List
        ? rawFasilitas.map((e) => e.toString()).toList()
        : <String>[];

    return Kos(
      id: json['id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      nama: (json['nama'] as String?) ?? '',
      area: (json['area'] as String?) ?? '',
      alamat: (json['alamat'] as String?) ?? '',
      harga: (json['harga'] as num).toInt(),
      tipeKos: (json['tipe_kos'] as String?) ?? 'Campur',
      fasilitas: fasilitasList,
      deskripsi: (json['deskripsi'] as String?) ?? '',
      kamarTersedia: (json['kamar_tersedia'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'owner_id': ownerId,
      'nama': nama.trim(),
      'area': area.trim(),
      'alamat': alamat.trim(),
      'harga': harga,
      'tipe_kos': tipeKos,
      'fasilitas': fasilitas,
      'deskripsi': deskripsi.trim(),
      'kamar_tersedia': kamarTersedia,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'nama': nama.trim(),
      'area': area.trim(),
      'alamat': alamat.trim(),
      'harga': harga,
      'tipe_kos': tipeKos,
      'fasilitas': fasilitas,
      'deskripsi': deskripsi.trim(),
      'kamar_tersedia': kamarTersedia,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  Kos copyWith({
    String? id,
    String? ownerId,
    String? nama,
    String? area,
    String? alamat,
    int? harga,
    String? tipeKos,
    List<String>? fasilitas,
    String? deskripsi,
    int? kamarTersedia,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Kos(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      nama: nama ?? this.nama,
      area: area ?? this.area,
      alamat: alamat ?? this.alamat,
      harga: harga ?? this.harga,
      tipeKos: tipeKos ?? this.tipeKos,
      fasilitas: fasilitas ?? this.fasilitas,
      deskripsi: deskripsi ?? this.deskripsi,
      kamarTersedia: kamarTersedia ?? this.kamarTersedia,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
