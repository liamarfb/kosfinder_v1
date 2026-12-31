import '../models/kos.dart';

class KosValidator {
  static String? validateNama(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama kos wajib diisi.';
    }
    return null;
  }

  static String? validateArea(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Area wajib diisi (mis. Banyuning, Penarukan).';
    }
    return null;
  }

  static String? validateAlamat(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat lengkap wajib diisi.';
    }
    return null;
  }

  static String? validateTipeKos(String? value) {
    if (value == null || !Kos.daftarTipeKos.contains(value)) {
      return 'Pilih tipe kos (Putra, Putri, atau Campur).';
    }
    return null;
  }

  static String? validateHarga(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Harga bulanan wajib diisi.';
    final parsed = int.tryParse(trimmed);
    if (parsed == null) return 'Harga harus berupa angka bulat tanpa titik/huruf.';
    if (parsed < 100000) return 'Harga minimal Rp100.000/bulan.';
    return null;
  }

  static String? validateKamarTersedia(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Jumlah kamar tersedia wajib diisi.';
    final parsed = int.tryParse(trimmed);
    if (parsed == null) return 'Jumlah kamar harus berupa angka bulat.';
    if (parsed < 0) return 'Jumlah kamar tidak boleh negatif (isi 0 jika penuh).';
    return null;
  }
}
