import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import 'auth_screen.dart';
import 'kos_detail_screen.dart';
import 'kos_form_screen.dart';

class MyKosScreen extends StatelessWidget {
  const MyKosScreen({super.key});

  Future<void> _changeKamar(BuildContext context, Kos kos, int delta) async {
    final nextCount = kos.kamarTersedia + delta;
    final provider = context.read<KosProvider>();
    final ok = await provider.updateKamarTersedia(kos, nextCount);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? (nextCount == 0
                  ? '"${kos.nama}" kini berstatus Penuh.'
                  : 'Kamar tersedia "${kos.nama}" diperbarui menjadi $nextCount.')
              : (provider.actionError ?? 'Gagal memperbarui jumlah kamar.'),
        ),
        backgroundColor: ok ? null : Colors.redAccent,
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context, Kos kos) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Kos?'),
        content: Text('Yakin ingin menghapus "${kos.nama}"? Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final provider = context.read<KosProvider>();
    final ok = await provider.deleteKos(kos.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '"${kos.nama}" berhasil dihapus.'
              : (provider.actionError ?? 'Gagal menghapus kos.'),
        ),
        backgroundColor: ok ? null : Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final kosProvider = context.watch<KosProvider>();

    if (!auth.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Kos Saya'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Silakan masuk sebagai pemilik untuk mengelola kos Anda.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthScreen()),
                    );
                  },
                  child: const Text('Masuk Pemilik'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final user = auth.currentUser!;
    final myItems = kosProvider.itemsByOwner(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kos Saya'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<KosProvider>().loadKos(),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Berhasil keluar dari akun pemilik.')),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const KosFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kos'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFEFF6FF),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              'Pemilik: ${user.email} • ${myItems.length} kos terdaftar',
              style: const TextStyle(
                color: Color(0xFF1E3A8A),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: myItems.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Anda belum menambahkan kos. Tekan tombol "Tambah Kos" di bawah.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 84),
                    itemCount: myItems.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final kos = myItems[index];
                      final kamarBg = kos.isPenuh
                          ? const Color(0xFFFEE2E2)
                          : const Color(0xFFCCFBF1);
                      final kamarFg = kos.isPenuh
                          ? const Color(0xFFB91C1C)
                          : const Color(0xFF0F766E);

                      return Card(
                        elevation: 1.5,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: Colors.blueGrey.shade100),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => KosDetailScreen(kos: kos),
                                          ),
                                        );
                                      },
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            kos.nama,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15.5,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${kos.area} • ${formatRupiah(kos.harga)} • ${kos.tipeKos}',
                                            style: TextStyle(
                                              color: Colors.blueGrey.shade700,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Ubah Kos',
                                    icon: const Icon(Icons.edit_outlined, color: Color(0xFF1565C0)),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => KosFormScreen(initialKos: kos),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus Kos',
                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                    onPressed: () => _confirmAndDelete(context, kos),
                                  ),
                                ],
                              ),
                              const Divider(height: 16),
                              Row(
                                children: [
                                  const Text(
                                    'Kamar:',
                                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kamarBg,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      kos.statusKamarLabel,
                                      style: TextStyle(
                                        color: kamarFg,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton.outlined(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Kurangi 1 kamar',
                                    onPressed: (kosProvider.isSubmitting || kos.kamarTersedia <= 0)
                                        ? null
                                        : () => _changeKamar(context, kos, -1),
                                    icon: const Icon(Icons.remove, size: 18),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton.outlined(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Tambah 1 kamar',
                                    onPressed: kosProvider.isSubmitting
                                        ? null
                                        : () => _changeKamar(context, kos, 1),
                                    icon: const Icon(Icons.add, size: 18),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
