import 'package:flutter/foundation.dart';
import '../models/kos.dart';
import '../repositories/kos_repository.dart';
import '../utils/kos_filter.dart';

class KosProvider extends ChangeNotifier {
  final KosRepository _repository;

  KosProvider(this._repository);

  List<Kos> _items = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;
  String? _actionError;

  String _query = '';
  int? _maxHarga;
  String? _tipeKos;
  Set<String> _selectedFasilitas = {};

  List<Kos> get items => List.unmodifiable(_items);
  List<Kos> get filteredItems => filterKos(
        _items,
        query: _query,
        maxHarga: _maxHarga,
        tipeKos: _tipeKos,
        fasilitas: _selectedFasilitas,
      );

  List<Kos> itemsByOwner(String ownerId) =>
      _items.where((k) => k.ownerId == ownerId).toList();

  Kos? findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;
  String? get actionError => _actionError;
  bool get isEmpty => !_isLoading && _error == null && _items.isEmpty;
  bool get isFilteredEmpty =>
      !_isLoading && _error == null && _items.isNotEmpty && filteredItems.isEmpty;

  String get query => _query;
  int? get maxHarga => _maxHarga;
  String? get tipeKos => _tipeKos;
  Set<String> get selectedFasilitas => Set.unmodifiable(_selectedFasilitas);

  bool get hasActiveFilter =>
      _query.trim().isNotEmpty ||
      _maxHarga != null ||
      (_tipeKos != null && _tipeKos!.isNotEmpty) ||
      _selectedFasilitas.isNotEmpty;

  int get activeFilterCount {
    int count = 0;
    if (_maxHarga != null) count++;
    if (_tipeKos != null && _tipeKos!.isNotEmpty) count++;
    if (_selectedFasilitas.isNotEmpty) count += _selectedFasilitas.length;
    return count;
  }

  Future<void> loadKos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _repository.fetchAllKos();
    } on KosFailure catch (e) {
      _error = e.message;
    } catch (_) {
      _error =
          'Gagal memuat data kos. Periksa koneksi internet Anda lalu coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createKos(Kos kos) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();
    try {
      final created = await _repository.createKos(kos);
      _items = [created, ..._items];
      return true;
    } on KosFailure catch (e) {
      _actionError = e.message;
      return false;
    } catch (_) {
      _actionError = 'Gagal menambah kos. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateKos(Kos kos) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();
    try {
      final updated = await _repository.updateKos(kos);
      _items = _items.map((item) => item.id == updated.id ? updated : item).toList();
      return true;
    } on KosFailure catch (e) {
      _actionError = e.message;
      return false;
    } catch (_) {
      _actionError = 'Gagal mengubah kos. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteKos(String kosId) async {
    _isSubmitting = true;
    _actionError = null;
    notifyListeners();
    try {
      await _repository.deleteKos(kosId);
      _items = _items.where((item) => item.id != kosId).toList();
      return true;
    } on KosFailure catch (e) {
      _actionError = e.message;
      return false;
    } catch (_) {
      _actionError = 'Gagal menghapus kos. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateKamarTersedia(Kos kos, int newCount) async {
    if (newCount < 0) {
      _actionError = 'Jumlah kamar tidak boleh negatif (isi 0 jika penuh).';
      notifyListeners();
      return false;
    }
    return updateKos(kos.copyWith(kamarTersedia: newCount));
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setFilters({
    int? maxHarga,
    String? tipeKos,
    Set<String>? fasilitas,
  }) {
    _maxHarga = maxHarga;
    _tipeKos = (tipeKos != null && tipeKos.trim().isEmpty) ? null : tipeKos;
    _selectedFasilitas = fasilitas != null ? Set<String>.from(fasilitas) : {};
    notifyListeners();
  }

  void resetFilters() {
    _query = '';
    _maxHarga = null;
    _tipeKos = null;
    _selectedFasilitas = {};
    notifyListeners();
  }
}
