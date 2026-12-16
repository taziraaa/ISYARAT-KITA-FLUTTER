import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class ModulCounts {
  final int materi;
  final int soal;
  const ModulCounts(this.materi, this.soal);
}

class AdminStatsService extends ChangeNotifier {
  AdminStatsService._();
  static final instance = AdminStatsService._();

  final _cache = <String, ModulCounts>{};
  final _loading = <String>{};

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
      final ref = FirebaseFirestore.instance.collection('moduls').doc(id);
      final r = await Future.wait([
        ref.collection('materi').count().get(),
        ref.collection('soal').count().get(),
      ]);
      final c = ModulCounts(r[0].count ?? 0, r[1].count ?? 0);
      _cache[id] = c;
      notifyListeners();
      return c;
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
}
