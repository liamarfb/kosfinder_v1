import 'package:flutter/foundation.dart';
import '../models/kos.dart';
import '../repositories/kos_repository.dart';
import '../utils/kos_filter.dart';

class KosProvider extends ChangeNotifier {
  final KosRepository _repository;

  KosProvider(this._repository);

  List<Kos> _items = [];
  bool _isLoading = false;
  String? _error;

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

  bool get isLoading => _isLoading;
  String? get error => _error;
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
    } catch (_) {
      _error =
          'Gagal memuat data kos. Periksa koneksi internet Anda lalu coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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
