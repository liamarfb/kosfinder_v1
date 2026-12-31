import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/kos_detail_screen.dart';
import 'package:kosfinder/widgets/kos_card.dart';
import 'package:provider/provider.dart';

class _InMemoryKosRepo extends KosRepository {
  final List<Kos> store;
  _InMemoryKosRepo(this.store);

  @override
  Future<List<Kos>> fetchAllKos() async => List<Kos>.from(store);

  @override
  Future<Kos> updateKos(Kos kos) async {
    final i = store.indexWhere((e) => e.id == kos.id);
    if (i != -1) store[i] = kos;
    return kos;
  }
}

void main() {
  group('Ketersediaan Kamar (US07-AC1, US07-AC2)', () {
    test('US07-AC1 & US07-AC2: update kamar 0 jadi Penuh dan tolak nilai negatif', () async {
      const awal = Kos(
        id: 'k1',
        ownerId: 'owner-1',
        nama: 'Kos Jinengdalem',
        area: 'Jinengdalem',
        alamat: 'Jl. Singaraja-Amlapura',
        harga: 850000,
        tipeKos: 'Campur',
        fasilitas: ['WiFi'],
        deskripsi: 'Nyaman',
        kamarTersedia: 2,
      );
      final repo = _InMemoryKosRepo([awal]);
      final provider = KosProvider(repo);
      await provider.loadKos();

      // US07-AC2: Tolak kamar negatif
      final negOk = await provider.updateKamarTersedia(provider.items.first, -1);
      expect(negOk, isFalse);
      expect(provider.actionError, contains('tidak boleh negatif'));
      expect(provider.items.first.kamarTersedia, 2);

      // US07-AC1: Ubah ke 0 -> status Penuh
      final zeroOk = await provider.updateKamarTersedia(provider.items.first, 0);
      expect(zeroOk, isTrue);
      expect(provider.items.first.isPenuh, isTrue);
      expect(provider.items.first.statusKamarLabel, 'Penuh');

      // Ubah ke 3 -> 3 kamar tersedia
      final threeOk = await provider.updateKamarTersedia(provider.items.first, 3);
      expect(threeOk, isTrue);
      expect(provider.items.first.statusKamarLabel, '3 kamar tersedia');
    });

    testWidgets('US07-AC1 UI: KosCard dan KosDetailScreen menampilkan Penuh saat kamar 0', (tester) async {
      const kosPenuh = Kos(
        id: 'k2',
        ownerId: 'owner-1',
        nama: 'Kos Kaliuntu Full',
        area: 'Kaliuntu',
        alamat: 'Jl. Diponegoro',
        harga: 1000000,
        tipeKos: 'Putri',
        fasilitas: ['WiFi', 'AC'],
        deskripsi: 'Sudah penuh',
        kamarTersedia: 0,
      );
      final repo = _InMemoryKosRepo([kosPenuh]);
      final provider = KosProvider(repo);
      await provider.loadKos();

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  KosCard(kos: kosPenuh, onTap: () {}),
                  const Expanded(child: KosDetailScreen(kos: kosPenuh)),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Penuh'), findsNWidgets(2));
    });
  });
}
