import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/utils/kos_filter.dart';

void main() {
  const sampleKos = [
    Kos(
      id: '1',
      ownerId: 'a',
      nama: 'Kos Singaraja Hemat',
      area: 'Singaraja',
      alamat: 'Jl. Ahmad Yani',
      harga: 900000,
      tipeKos: 'Putra',
      fasilitas: ['WiFi', 'AC', 'Parkir'],
      deskripsi: 'Dekat kampus',
      kamarTersedia: 3,
    ),
    Kos(
      id: '2',
      ownerId: 'a',
      nama: 'Kos Singaraja Eksklusif',
      area: 'Singaraja',
      alamat: 'Jl. Udayana',
      harga: 2500000,
      tipeKos: 'Putra',
      fasilitas: ['WiFi', 'AC', 'KM Dalam'],
      deskripsi: 'Fasilitas lengkap',
      kamarTersedia: 1,
    ),
    Kos(
      id: '3',
      ownerId: 'b',
      nama: 'Kos Melati Banyuning',
      area: 'Banyuning',
      alamat: 'Jl. Gempol',
      harga: 850000,
      tipeKos: 'Putri',
      fasilitas: ['WiFi'],
      deskripsi: 'Khusus putri',
      kamarTersedia: 0,
    ),
  ];

  group('filterKos (US02 & US03)', () {
    test('US02-AC1: pencarian singaraja dan Singaraja memberi hasil sama', () {
      final lower = filterKos(sampleKos, query: 'singaraja');
      final title = filterKos(sampleKos, query: 'Singaraja');

      expect(lower.length, 2);
      expect(lower.map((e) => e.id).toList(), title.map((e) => e.id).toList());
    });

    test('US02-AC2: pencarian area tidak ada menghasilkan list kosong', () {
      final res = filterKos(sampleKos, query: 'Denpasar');
      expect(res, isEmpty);
    });

    test('US03-AC1: filter harga maks Rp2.000.000 + Putra + WiFi & AC', () {
      final res = filterKos(
        sampleKos,
        maxHarga: 2000000,
        tipeKos: 'Putra',
        fasilitas: {'WiFi', 'AC'},
      );

      expect(res.length, 1);
      expect(res.first.id, '1');
      expect(res.first.harga, 900000);
    });

    test('US03-AC2: filter fasilitas logika AND menolak kos yang hanya punya sebagian fasilitas', () {
      final res = filterKos(
        sampleKos,
        tipeKos: 'Putri',
        fasilitas: {'WiFi', 'AC'},
      );
      expect(res, isEmpty);
    });

    test('tanpa filter mengembalikan semua kos termasuk yang Penuh', () {
      final res = filterKos(sampleKos);
      expect(res.length, 3);
    });
  });
}
