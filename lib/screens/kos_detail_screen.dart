import 'package:flutter/material.dart';
import '../models/kos.dart';
import '../utils/format_rupiah.dart';

class KosDetailScreen extends StatelessWidget {
  final Kos kos;

  const KosDetailScreen({super.key, required this.kos});

  @override
  Widget build(BuildContext context) {
    final kamarBg = kos.isPenuh ? const Color(0xFFFEE2E2) : const Color(0xFFCCFBF1);
    final kamarFg = kos.isPenuh ? const Color(0xFFB91C1C) : const Color(0xFF0F766E);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kos'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 1.5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kos.nama,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  formatRupiah(kos.harga),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.people_outline, size: 16),
                      label: Text('Tipe: ${kos.tipeKos}'),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: kamarBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        kos.statusKamarLabel,
                        style: TextStyle(color: kamarFg, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                const Text('Lokasi', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Area: ${kos.area}'),
                Text('Alamat: ${kos.alamat}'),
                const SizedBox(height: 16),
                const Text('Fasilitas', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (kos.fasilitas.isEmpty)
                  const Text('Belum ada informasi fasilitas.')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: kos.fasilitas
                        .map((f) => Chip(label: Text(f)))
                        .toList(),
                  ),
                const SizedBox(height: 16),
                const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  kos.deskripsi.isEmpty ? 'Tidak ada deskripsi tambahan.' : kos.deskripsi,
                  style: const TextStyle(height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
