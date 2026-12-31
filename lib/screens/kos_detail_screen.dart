import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/kos.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';

class KosDetailScreen extends StatelessWidget {
  final Kos kos;

  const KosDetailScreen({super.key, required this.kos});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider?>();
    final currentKos = provider?.findById(kos.id) ?? kos;
    final kamarBg =
        currentKos.isPenuh ? const Color(0xFFFEE2E2) : const Color(0xFFCCFBF1);
    final kamarFg =
        currentKos.isPenuh ? const Color(0xFFB91C1C) : const Color(0xFF0F766E);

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
                  currentKos.nama,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  formatRupiah(currentKos.harga),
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
                      label: Text('Tipe: ${currentKos.tipeKos}'),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: kamarBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            currentKos.isPenuh
                                ? Icons.block
                                : Icons.meeting_room_outlined,
                            size: 15,
                            color: kamarFg,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            currentKos.statusKamarLabel,
                            style: TextStyle(color: kamarFg, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                const Text('Lokasi', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Area: ${currentKos.area}'),
                Text('Alamat: ${currentKos.alamat}'),
                const SizedBox(height: 16),
                const Text('Fasilitas', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (currentKos.fasilitas.isEmpty)
                  const Text('Belum ada informasi fasilitas.')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: currentKos.fasilitas
                        .map((f) => Chip(label: Text(f)))
                        .toList(),
                  ),
                const SizedBox(height: 16),
                const Text('Deskripsi', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  currentKos.deskripsi.isEmpty
                      ? 'Tidak ada deskripsi tambahan.'
                      : currentKos.deskripsi,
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
