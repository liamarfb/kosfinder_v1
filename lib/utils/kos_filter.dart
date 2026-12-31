import '../models/kos.dart';

/// Menyaring daftar kos berdasarkan:
/// - [query]: pencarian area atau nama kos (case-insensitive).
/// - [maxHarga]: batas harga maksimal bulanan (inklusif).
/// - [tipeKos]: Putra / Putri / Campur (null/kosong = semua).
/// - [fasilitas]: logika AND (kos harus memiliki SEMUA fasilitas terpilih).
List<Kos> filterKos(
  List<Kos> source, {
  String query = '',
  int? maxHarga,
  String? tipeKos,
  Set<String> fasilitas = const {},
}) {
  final q = query.trim().toLowerCase();
  final targetTipe = tipeKos?.trim().toLowerCase() ?? '';
  final requiredFacilities = fasilitas
      .map((f) => f.trim().toLowerCase())
      .where((f) => f.isNotEmpty)
      .toSet();

  return source.where((kos) {
    if (q.isNotEmpty) {
      final areaMatch = kos.area.toLowerCase().contains(q);
      final namaMatch = kos.nama.toLowerCase().contains(q);
      if (!areaMatch && !namaMatch) return false;
    }

    if (maxHarga != null && kos.harga > maxHarga) {
      return false;
    }

    if (targetTipe.isNotEmpty && kos.tipeKos.toLowerCase() != targetTipe) {
      return false;
    }

    if (requiredFacilities.isNotEmpty) {
      final kosFacilities = kos.fasilitas.map((f) => f.trim().toLowerCase()).toSet();
      if (!kosFacilities.containsAll(requiredFacilities)) {
        return false;
      }
    }

    return true;
  }).toList();
}
