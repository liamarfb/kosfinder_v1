import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/kos_provider.dart';
import '../widgets/kos_card.dart';
import 'about_screen.dart';
import 'kos_detail_screen.dart';

class KosListScreen extends StatefulWidget {
  const KosListScreen({super.key});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<KosProvider>().loadKos();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<KosProvider>().loadKos(),
          ),
          IconButton(
            tooltip: 'Tentang Aplikasi',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(KosProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                provider.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => context.read<KosProvider>().loadKos(),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<KosProvider>().loadKos(),
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Icon(Icons.home_work_outlined, size: 52, color: Colors.blueGrey),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Belum ada data kos tersedia',
                style: TextStyle(fontSize: 15, color: Colors.blueGrey),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<KosProvider>().loadKos(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final kos = provider.items[index];
          return KosCard(
            kos: kos,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => KosDetailScreen(kos: kos)),
              );
            },
          );
        },
      ),
    );
  }
}
