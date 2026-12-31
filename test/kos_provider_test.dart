import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeKosRepository extends KosRepository {
  List<Kos> dataToReturn = [];
  bool shouldThrow = false;
  KosFailure? failureToThrow;

  @override
  Future<List<Kos>> fetchAllKos() async {
    if (failureToThrow != null) {
      throw failureToThrow!;
    }
    if (shouldThrow) {
      throw Exception('SocketException: offline');
    }
    return dataToReturn;
  }
}

void main() {
  group('KosProvider (US01, US02, US03)', () {
    test('US01-AC1: memuat daftar kos dengan sukses', () async {
      final repo = _FakeKosRepository()
        ..dataToReturn = const [
          Kos(
            id: '1',
            ownerId: 'owner-a',
            nama: 'Kos Banyuning Asri',
            area: 'Banyuning',
            alamat: 'Jl. Gempol No. 5',
            harga: 900000,
            tipeKos: 'Putra',
            fasilitas: ['WiFi', 'Parkir'],
            deskripsi: 'Tenang dan bersih',
            kamarTersedia: 2,
          ),
        ];
      final provider = KosProvider(repo);

      await provider.loadKos();

      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
      expect(provider.isEmpty, isFalse);
      expect(provider.items.length, 1);
      expect(provider.items.first.nama, 'Kos Banyuning Asri');
    });

    test('US01-AC2: menangani data kosong tanpa error', () async {
      final repo = _FakeKosRepository()..dataToReturn = [];
      final provider = KosProvider(repo);

      await provider.loadKos();

      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
      expect(provider.items, isEmpty);
      expect(provider.isEmpty, isTrue);
    });

    test('US01-AC3: menangani koneksi gagal dengan pesan ramah dan bisa coba lagi', () async {
      final repo = _FakeKosRepository()..shouldThrow = true;
      final provider = KosProvider(repo);

      await provider.loadKos();

      expect(provider.isLoading, isFalse);
      expect(provider.error, contains('Gagal memuat data kos'));
      expect(provider.items, isEmpty);

      repo.shouldThrow = false;
      repo.dataToReturn = const [
        Kos(
          id: '2',
          ownerId: 'owner-a',
          nama: 'Kos Penarukan',
          area: 'Penarukan',
          alamat: 'Jl. Raya Penarukan',
          harga: 1100000,
          tipeKos: 'Putri',
          fasilitas: ['WiFi'],
          deskripsi: '',
          kamarTersedia: 1,
        ),
      ];
      await provider.loadKos();

      expect(provider.error, isNull);
      expect(provider.items.length, 1);
    });

    test('US02 & US03: pencarian, filter harga/tipe/fasilitas AND, hasil kosong, dan reset', () async {
      final repo = _FakeKosRepository()
        ..dataToReturn = const [
          Kos(
            id: '1',
            ownerId: 'a',
            nama: 'Kos Singaraja Hemat',
            area: 'Singaraja',
            alamat: 'Jl. Ahmad Yani',
            harga: 900000,
            tipeKos: 'Putra',
            fasilitas: ['WiFi', 'AC'],
            deskripsi: '',
            kamarTersedia: 2,
          ),
          Kos(
            id: '2',
            ownerId: 'a',
            nama: 'Kos Singaraja Mewah',
            area: 'Singaraja',
            alamat: 'Jl. Udayana',
            harga: 2500000,
            tipeKos: 'Putra',
            fasilitas: ['WiFi', 'AC'],
            deskripsi: '',
            kamarTersedia: 1,
          ),
        ];
      final provider = KosProvider(repo);
      await provider.loadKos();

      provider.setQuery('singaraja');
      expect(provider.filteredItems.length, 2);

      provider.setFilters(maxHarga: 2000000, tipeKos: 'Putra', fasilitas: {'WiFi', 'AC'});
      expect(provider.filteredItems.length, 1);
      expect(provider.filteredItems.first.harga, 900000);
      expect(provider.isFilteredEmpty, isFalse);

      provider.setQuery('Denpasar');
      expect(provider.filteredItems, isEmpty);
      expect(provider.isFilteredEmpty, isTrue);

      provider.resetFilters();
      expect(provider.hasActiveFilter, isFalse);
      expect(provider.filteredItems.length, 2);
    });

    test('Audit #2: menampilkan pesan KosFailure spesifik dari server saat loadKos gagal', () async {
      final repo = _FakeKosRepository()
        ..failureToThrow = const KosFailure('Gagal memuat data kos dari server: relation "kos" does not exist');
      final provider = KosProvider(repo);

      await provider.loadKos();

      expect(provider.isLoading, isFalse);
      expect(provider.error, contains('Gagal memuat data kos dari server'));
    });
  });
}
