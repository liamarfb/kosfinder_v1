import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/format_rupiah.dart';
import '../widgets/kos_card.dart';
import '../widgets/kos_filter_sheet.dart';
import 'about_screen.dart';
import 'auth_screen.dart';
import 'kos_detail_screen.dart';
import 'my_kos_screen.dart';

class KosListScreen extends StatefulWidget {
  const KosListScreen({super.key});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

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
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openFilterSheet() async {
    final provider = context.read<KosProvider>();
    final result = await showModalBottomSheet<KosFilterResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => KosFilterSheet(
        initialMaxHarga: provider.maxHarga,
        initialTipeKos: provider.tipeKos,
        initialFasilitas: provider.selectedFasilitas,
      ),
    );
    if (!mounted || result == null) return;
    context.read<KosProvider>().setFilters(
          maxHarga: result.maxHarga,
          tipeKos: result.tipeKos,
          fasilitas: result.fasilitas,
        );
  }

  void _resetAllFilters() {
    _searchCtrl.clear();
    context.read<KosProvider>().resetFilters();
  }

  Future<void> _handleLogout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berhasil keluar dari akun pemilik.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          if (!auth.isLoggedIn)
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                );
              },
              icon: const Icon(Icons.login, color: Colors.white, size: 18),
              label: const Text('Pemilik', style: TextStyle(color: Colors.white)),
            )
          else
            PopupMenuButton<String>(
              tooltip: 'Akun Pemilik',
              icon: const Icon(Icons.account_circle, color: Colors.white),
              onSelected: (value) {
                if (value == 'my_kos') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyKosScreen()),
                  );
                } else if (value == 'logout') {
                  _handleLogout();
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Text(
                    auth.currentUser?.email ?? 'Pemilik',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'my_kos',
                  child: Row(
                    children: [
                      Icon(Icons.home_work_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('Kos Saya'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, size: 18),
                      SizedBox(width: 8),
                      Text('Keluar'),
                    ],
                  ),
                ),
              ],
            ),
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
      body: Column(
        children: [
          if (auth.isLoggedIn)
            Container(
              width: double.infinity,
              color: const Color(0xFFEFF6FF),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pemilik: ${auth.currentUser?.email ?? ''}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF1E3A8A),
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyKosScreen()),
                      );
                    },
                    icon: const Icon(Icons.home_work_outlined, size: 16),
                    label: const Text('Kos Saya'),
                  ),
                ],
              ),
            ),
          _buildSearchAndFilterBar(provider),
          if (provider.activeFilterCount > 0) _buildActiveFilterSummary(provider),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterBar(KosProvider provider) {
    final filterCount = provider.activeFilterCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => context.read<KosProvider>().setQuery(v),
              decoration: InputDecoration(
                hintText: 'Cari area atau nama kos (mis. Singaraja)...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: provider.query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          context.read<KosProvider>().setQuery('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.blueGrey.shade50,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: _openFilterSheet,
            icon: const Icon(Icons.tune, size: 18),
            label: Text(filterCount > 0 ? 'Filter ($filterCount)' : 'Filter'),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFilterSummary(KosProvider provider) {
    final chips = <String>[
      if (provider.maxHarga != null)
        '≤ ${formatRupiah(provider.maxHarga!, perBulan: false)}',
      if (provider.tipeKos != null) provider.tipeKos!,
      ...provider.selectedFasilitas,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: chips
                  .map((c) => Chip(
                        label: Text(c, style: const TextStyle(fontSize: 12)),
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
          ),
          TextButton(
            onPressed: _resetAllFilters,
            child: const Text('Reset'),
          ),
        ],
      ),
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
            SizedBox(height: 100),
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

    if (provider.isFilteredEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off, size: 48, color: Colors.blueGrey),
              const SizedBox(height: 12),
              const Text(
                'Kos tidak ditemukan sesuai pencarian/filter',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.blueGrey),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _resetAllFilters,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Pencarian & Filter'),
              ),
            ],
          ),
        ),
      );
    }

    final list = provider.filteredItems;
    return RefreshIndicator(
      onRefresh: () => context.read<KosProvider>().loadKos(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final kos = list[index];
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
