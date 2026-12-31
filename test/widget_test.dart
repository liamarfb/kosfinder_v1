import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _StubKosRepository implements KosRepository {
  List<Kos> items;
  bool shouldThrow;

  _StubKosRepository({this.items = const [], this.shouldThrow = false});

  @override
  Future<List<Kos>> fetchAllKos() async {
    if (shouldThrow) throw Exception('offline');
    return items;
  }
}

void main() {
  testWidgets('US01-AC1: daftar kos tampil dan dapat membuka detail kos', (tester) async {
    final repo = _StubKosRepository(
      items: const [
        Kos(
          id: 'k1',
          ownerId: 'u1',
          nama: 'Kos Melati Banyuning',
          area: 'Banyuning',
          alamat: 'Jl. Gempol No. 12',
          harga: 900000,
          tipeKos: 'Putri',
          fasilitas: ['WiFi', 'KM Dalam'],
          deskripsi: 'Dekat kampus Undiksha',
          kamarTersedia: 3,
        ),
      ],
    );

    await tester.pumpWidget(KosFinderApp(kosRepository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati Banyuning'), findsOneWidget);
    expect(find.text('Rp900.000/bulan'), findsOneWidget);
    expect(find.text('3 kamar tersedia'), findsOneWidget);

    await tester.tap(find.text('Kos Melati Banyuning'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Kos'), findsOneWidget);
    expect(find.text('Dekat kampus Undiksha'), findsOneWidget);
  });

  testWidgets('US01-AC2: tampil pesan kosong saat tidak ada data kos', (tester) async {
    final repo = _StubKosRepository(items: const []);
    await tester.pumpWidget(KosFinderApp(kosRepository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada data kos tersedia'), findsOneWidget);
  });

  testWidgets('US01-AC3: tampil pesan error dan tombol Coba Lagi saat koneksi gagal', (tester) async {
    final repo = _StubKosRepository(shouldThrow: true);
    await tester.pumpWidget(KosFinderApp(kosRepository: repo));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat data kos'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('Halaman About menampilkan NIM dan Nama SE', (tester) async {
    final repo = _StubKosRepository(items: const []);
    await tester.pumpWidget(KosFinderApp(kosRepository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('2415051087 - Liam Arta Febrio'), findsOneWidget);
  });
}
