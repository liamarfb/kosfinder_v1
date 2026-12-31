import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/kos_validator.dart';

class KosFormScreen extends StatefulWidget {
  final Kos? initialKos;

  const KosFormScreen({super.key, this.initialKos});

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _areaCtrl;
  late final TextEditingController _alamatCtrl;
  late final TextEditingController _hargaCtrl;
  late final TextEditingController _kamarCtrl;
  late final TextEditingController _deskripsiCtrl;
  late String _tipeKos;
  late Set<String> _fasilitas;

  bool get _isEdit => widget.initialKos != null;

  @override
  void initState() {
    super.initState();
    final k = widget.initialKos;
    _namaCtrl = TextEditingController(text: k?.nama ?? '');
    _areaCtrl = TextEditingController(text: k?.area ?? '');
    _alamatCtrl = TextEditingController(text: k?.alamat ?? '');
    _hargaCtrl = TextEditingController(text: k != null ? '${k.harga}' : '');
    _kamarCtrl = TextEditingController(text: k != null ? '${k.kamarTersedia}' : '1');
    _deskripsiCtrl = TextEditingController(text: k?.deskripsi ?? '');
    _tipeKos = k?.tipeKos ?? Kos.daftarTipeKos.first;
    _fasilitas = Set<String>.from(k?.fasilitas ?? const []);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _areaCtrl.dispose();
    _alamatCtrl.dispose();
    _hargaCtrl.dispose();
    _kamarCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ownerId = auth.currentUser?.id;
    if (ownerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi pemilik tidak ditemukan. Silakan login ulang.')),
      );
      return;
    }

    final kos = Kos(
      id: widget.initialKos?.id ?? '',
      ownerId: widget.initialKos?.ownerId ?? ownerId,
      nama: _namaCtrl.text.trim(),
      area: _areaCtrl.text.trim(),
      alamat: _alamatCtrl.text.trim(),
      harga: int.parse(_hargaCtrl.text.trim()),
      tipeKos: _tipeKos,
      fasilitas: _fasilitas.toList(),
      deskripsi: _deskripsiCtrl.text.trim(),
      kamarTersedia: int.parse(_kamarCtrl.text.trim()),
    );

    final kosProvider = context.read<KosProvider>();
    final ok = _isEdit
        ? await kosProvider.updateKos(kos)
        : await kosProvider.createKos(kos);

    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(kosProvider.actionError ?? 'Gagal menyimpan data kos.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEdit ? 'Data kos berhasil diperbarui.' : 'Kos baru berhasil ditambahkan.'),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<KosProvider>().isSubmitting;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Data Kos' : 'Tambah Kos Baru'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Kos *',
                  hintText: 'Contoh: Kos Melati Banyuning',
                  border: OutlineInputBorder(),
                ),
                validator: KosValidator.validateNama,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _areaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Area *',
                  hintText: 'Contoh: Banyuning, Penarukan, Singaraja',
                  border: OutlineInputBorder(),
                ),
                validator: KosValidator.validateArea,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _alamatCtrl,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lengkap *',
                  border: OutlineInputBorder(),
                ),
                validator: KosValidator.validateAlamat,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hargaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga per Bulan (Rp, angka bulat) *',
                  hintText: 'Contoh: 900000',
                  border: OutlineInputBorder(),
                ),
                validator: KosValidator.validateHarga,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _kamarCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Kamar Tersedia (0 = Penuh) *',
                  border: OutlineInputBorder(),
                ),
                validator: KosValidator.validateKamarTersedia,
              ),
              const SizedBox(height: 14),
              const Text('Tipe Kos *', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: Kos.daftarTipeKos.map((tipe) {
                  return ChoiceChip(
                    label: Text(tipe),
                    selected: _tipeKos == tipe,
                    onSelected: (_) => setState(() => _tipeKos = tipe),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const Text('Fasilitas (opsional)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: Kos.daftarFasilitas.map((f) {
                  return FilterChip(
                    label: Text(f),
                    selected: _fasilitas.contains(f),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _fasilitas.add(f);
                        } else {
                          _fasilitas.remove(f);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _deskripsiCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Tambahan (opsional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: isSubmitting ? null : _submit,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save),
                label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Kos'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
