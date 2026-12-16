import 'package:flutter/foundation.dart';

import '../../models/modul_counts.dart';
import '../../repositories/admin_repository.dart';

/// Cache jumlah materi dan soal per modul untuk daftar modul admin.
class AdminStatsViewModel extends ChangeNotifier {
  AdminStatsViewModel(this._repo);

  final AdminRepository _repo;
  final _cache = <String, ModulCounts>{};
  final _loading = <String>{};
  bool _disposed = false;

  ModulCounts? countsOf(String id) => _cache[id];

  /// Muat jumlah untuk id yang belum ada di cache. Aman dipanggil berulang.
  void ensure(Iterable<String> ids) {
    for (final id in ids) {
      if (!_cache.containsKey(id) && !_loading.contains(id)) load(id);
    }
  }

  Future<ModulCounts?> load(String id) async {
    _loading.add(id);
    try {
      final counts = await _repo.hitungIsi(id);
      _cache[id] = counts;
      notifyListeners();
      return counts;
    } catch (_) {
      return null; // tampil "—"; dicoba lagi pada rebuild berikutnya
    } finally {
      _loading.remove(id);
    }
  }

  Future<void> refresh(String id) => load(id);

  void forget(String id) {
    _cache.remove(id);
    notifyListeners();
  }

  void clear() {
    _cache.clear();
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
