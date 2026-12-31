import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeKosRepository implements KosRepository {
  List<Kos> dataToReturn = [];
  bool shouldThrow = false;

  @override
  Future<List<Kos>> fetchAllKos() async {
    if (shouldThrow) {
      throw Exception('SocketException: offline');
    }
    return dataToReturn;
  }
}

void main() {
  group('KosProvider (US01-AC1, US01-AC2, US01-AC3)', () {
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

      // Coba lagi saat koneksi pulih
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
  });
}
