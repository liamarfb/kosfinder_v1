import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/utils/format_rupiah.dart';

void main() {
  group('Kos model (US01-AC1)', () {
    test('fromJson mem-parsing seluruh field dengan benar', () {
      final kos = Kos.fromJson({
        'id': 'uuid-1',
        'owner_id': 'owner-1',
        'nama': 'Kos Melati Banyuning',
        'area': 'Banyuning',
        'alamat': 'Jl. Gempol No. 12',
        'harga': 900000,
        'tipe_kos': 'Putri',
        'fasilitas': ['WiFi', 'KM Dalam'],
        'deskripsi': 'Dekat kampus Undiksha',
        'kamar_tersedia': 3,
        'created_at': '2026-12-30T10:00:00Z',
      });

      expect(kos.id, 'uuid-1');
      expect(kos.ownerId, 'owner-1');
      expect(kos.nama, 'Kos Melati Banyuning');
      expect(kos.harga, 900000);
      expect(kos.tipeKos, 'Putri');
      expect(kos.fasilitas, ['WiFi', 'KM Dalam']);
      expect(kos.kamarTersedia, 3);
      expect(kos.isPenuh, isFalse);
      expect(kos.statusKamarLabel, '3 kamar tersedia');
    });

    test('statusKamarLabel mengembalikan Penuh saat kamar_tersedia == 0', () {
      final kos = Kos.fromJson({
        'id': 'uuid-2',
        'owner_id': 'owner-1',
        'nama': 'Kos Penuh',
        'area': 'Penarukan',
        'alamat': 'Jl. Raya Penarukan',
        'harga': 1200000,
        'tipe_kos': 'Putra',
        'fasilitas': <String>[],
        'deskripsi': '',
        'kamar_tersedia': 0,
      });

      expect(kos.isPenuh, isTrue);
      expect(kos.statusKamarLabel, 'Penuh');
    });

    test('toInsertMap menyertakan owner_id dan toUpdateMap tidak mengubah owner_id', () {
      const kos = Kos(
        id: 'uuid-1',
        ownerId: 'owner-1',
        nama: '  Kos Mawar  ',
        area: ' Kampung Baru ',
        alamat: ' Jl. Ahmad Yani ',
        harga: 1500000,
        tipeKos: 'Campur',
        fasilitas: ['WiFi', 'AC'],
        deskripsi: ' Bersih ',
        kamarTersedia: 2,
      );

      final insertMap = kos.toInsertMap();
      expect(insertMap['owner_id'], 'owner-1');
      expect(insertMap['nama'], 'Kos Mawar');
      expect(insertMap['harga'], 1500000);

      final updateMap = kos.toUpdateMap();
      expect(updateMap.containsKey('owner_id'), isFalse);
      expect(updateMap['area'], 'Kampung Baru');
    });
  });

  group('formatRupiah', () {
    test('memformat angka dengan pemisah ribuan titik', () {
      expect(formatRupiah(900000), 'Rp900.000/bulan');
      expect(formatRupiah(2500000), 'Rp2.500.000/bulan');
      expect(formatRupiah(2000000, perBulan: false), 'Rp2.000.000');
      expect(formatRupiah(0, perBulan: false), 'Rp0');
    });
  });
}
