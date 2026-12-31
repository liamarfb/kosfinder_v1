import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/kos.dart';
import '../utils/format_rupiah.dart';

class KosFilterResult {
  final int? maxHarga;
  final String? tipeKos;
  final Set<String> fasilitas;

  const KosFilterResult({
    this.maxHarga,
    this.tipeKos,
    this.fasilitas = const {},
  });
}

class KosFilterSheet extends StatefulWidget {
  final int? initialMaxHarga;
  final String? initialTipeKos;
  final Set<String> initialFasilitas;

  const KosFilterSheet({
    super.key,
    this.initialMaxHarga,
    this.initialTipeKos,
    this.initialFasilitas = const {},
  });

  @override
  State<KosFilterSheet> createState() => _KosFilterSheetState();
}

class _KosFilterSheetState extends State<KosFilterSheet> {
  static const List<int?> _presetHarga = [
    null,
    1000000,
    1500000,
    2000000,
    3000000,
  ];

  int? _maxHarga;
  String? _tipeKos;
  late Set<String> _fasilitas;
  late TextEditingController _customHargaCtrl;

  @override
  void initState() {
    super.initState();
    _maxHarga = widget.initialMaxHarga;
    _tipeKos = widget.initialTipeKos;
    _fasilitas = Set<String>.from(widget.initialFasilitas);
    _customHargaCtrl = TextEditingController(
      text: _maxHarga != null ? _maxHarga.toString() : '',
    );
  }

  @override
  void dispose() {
    _customHargaCtrl.dispose();
    super.dispose();
  }

  void _apply() {
    final raw = _customHargaCtrl.text.trim();
    final parsed = raw.isEmpty ? null : int.tryParse(raw);
    Navigator.pop(
      context,
      KosFilterResult(
        maxHarga: raw.isEmpty ? null : parsed,
        tipeKos: _tipeKos,
        fasilitas: _fasilitas,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filter Pencarian Kos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _maxHarga = null;
                      _tipeKos = null;
                      _fasilitas.clear();
                      _customHargaCtrl.clear();
                    });
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Harga Maksimal / Bulan', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _presetHarga.map((harga) {
                final selected = _maxHarga == harga;
                final label = harga == null ? 'Semua' : '≤ ${formatRupiah(harga, perBulan: false)}';
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _maxHarga = harga;
                      _customHargaCtrl.text = harga == null ? '' : harga.toString();
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _customHargaCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Atau ketik harga maks (angka saja, mis. 2000000)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) {
                setState(() => _maxHarga = int.tryParse(v.trim()));
              },
            ),
            const SizedBox(height: 16),
            const Text('Tipe Kos', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Semua'),
                  selected: _tipeKos == null,
                  onSelected: (_) => setState(() => _tipeKos = null),
                ),
                ...Kos.daftarTipeKos.map(
                  (t) => ChoiceChip(
                    label: Text(t),
                    selected: _tipeKos == t,
                    onSelected: (_) => setState(() => _tipeKos = t),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Fasilitas (harus memiliki semua yang dipilih)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: Kos.daftarFasilitas.map((f) {
                final selected = _fasilitas.contains(f);
                return FilterChip(
                  label: Text(f),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _fasilitas.add(f);
                      } else {
                        _fasilitas.remove(f);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _apply,
                child: const Text('Terapkan Filter'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
