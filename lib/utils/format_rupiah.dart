/// Memformat angka integer ke string Rupiah dengan pemisah titik ribuan.
/// Contoh: 900000 -> "Rp900.000/bulan" (jika perBulan true) atau "Rp900.000".
String formatRupiah(int amount, {bool perBulan = true}) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    if (i > 0 && posFromRight % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  final prefix = isNegative ? '-Rp' : 'Rp';
  final suffix = perBulan ? '/bulan' : '';
  return '$prefix$buffer$suffix';
}
