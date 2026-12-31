import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/utils/kos_validator.dart';

class _RlsSimulatedKosRepository extends KosRepository {
  String? activeUserId;
  final List<Kos> _store = [];
  int _seq = 1;

  @override
  Future<List<Kos>> fetchAllKos() async => List<Kos>.from(_store);

  @override
  Future<Kos> createKos(Kos kos) async {
    if (activeUserId == null || activeUserId != kos.ownerId) {
      throw const KosFailure('Akses ditolak oleh RLS: silakan login sebagai pemilik.');
    }
    final created = kos.copyWith(id: 'kos-${_seq++}');
    _store.insert(0, created);
    return created;
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    final idx = _store.indexWhere((e) => e.id == kos.id);
    if (idx == -1 || _store[idx].ownerId != activeUserId) {
      throw const KosFailure(
        'Akses ditolak: Anda hanya dapat mengubah kos milik Anda sendiri.',
      );
    }
    _store[idx] = kos;
    return kos;
  }

  @override
  Future<void> deleteKos(String kosId) async {
    final idx = _store.indexWhere((e) => e.id == kosId);
    if (idx == -1 || _store[idx].ownerId != activeUserId) {
      throw const KosFailure(
        'Akses ditolak: Anda hanya dapat menghapus kos milik Anda sendiri.',
      );
    }
    _store.removeAt(idx);
  }
}

void main() {
  group('KosValidator (US05-AC2, US07-AC2)', () {
    test('menolak field wajib kosong, harga < 100000 / non-angka, dan kamar negatif', () {
      expect(KosValidator.validateNama(''), isNotNull);
      expect(KosValidator.validateArea('   '), isNotNull);
      expect(KosValidator.validateAlamat(null), isNotNull);
      expect(KosValidator.validateTipeKos('Bebas'), isNotNull);
      expect(KosValidator.validateHarga('abc'), isNotNull);
      expect(KosValidator.validateHarga('50000'), isNotNull);
      expect(KosValidator.validateKamarTersedia('-1'), isNotNull);
      expect(KosValidator.validateKamarTersedia('dua'), isNotNull);

      expect(KosValidator.validateNama('Kos Melati'), isNull);
      expect(KosValidator.validateHarga('900000'), isNull);
      expect(KosValidator.validateKamarTersedia('0'), isNull);
    });
  });

  group('KosProvider CRUD & RLS (US05, US06)', () {
    test('US05-AC1, US06-AC1, US06-AC2, US06-AC3: Pemilik A CRUD sukses, Pemilik B ditolak RLS', () async {
      final repo = _RlsSimulatedKosRepository()..activeUserId = 'pemilik-A';
      final provider = KosProvider(repo);

      // US05-AC1: Pemilik A menambah kos
      final createdOk = await provider.createKos(
        const Kos(
          id: '',
          ownerId: 'pemilik-A',
          nama: 'Kos Mawar Banyuning',
          area: 'Banyuning',
          alamat: 'Jl. Gempol 10',
          harga: 950000,
          tipeKos: 'Putri',
          fasilitas: ['WiFi'],
          deskripsi: 'Bersih',
          kamarTersedia: 3,
        ),
      );
      expect(createdOk, isTrue);
      expect(provider.items.length, 1);
      final kosMilikA = provider.items.first;
      expect(provider.itemsByOwner('pemilik-A').length, 1);

      // US06-AC1: Pemilik A mengubah kos miliknya sendiri
      final updateOk = await provider.updateKos(
        kosMilikA.copyWith(harga: 1050000, fasilitas: ['WiFi', 'AC']),
      );
      expect(updateOk, isTrue);
      expect(provider.items.first.harga, 1050000);

      // US06-AC3: Login sebagai Pemilik B -> ubah & hapus kos Pemilik A DITOLAK
      repo.activeUserId = 'pemilik-B';
      final hijackUpdate = await provider.updateKos(
        provider.items.first.copyWith(harga: 100000),
      );
      expect(hijackUpdate, isFalse);
      expect(provider.actionError, contains('Akses ditolak'));
      expect(provider.items.first.harga, 1050000); // Data Pemilik A tidak berubah

      final hijackDelete = await provider.deleteKos(kosMilikA.id);
      expect(hijackDelete, isFalse);
      expect(provider.actionError, contains('Akses ditolak'));
      expect(provider.items.length, 1);

      // US06-AC2: Kembali sebagai Pemilik A -> hapus kos miliknya sendiri sukses
      repo.activeUserId = 'pemilik-A';
      final deleteOk = await provider.deleteKos(kosMilikA.id);
      expect(deleteOk, isTrue);
      expect(provider.items, isEmpty);
    });
  });
}
