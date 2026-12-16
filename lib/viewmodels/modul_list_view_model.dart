import '../models/modul.dart';
import '../models/progress_entry.dart';
import '../repositories/modul_repository.dart';
import '../repositories/progress_repository.dart';
import 'load_status.dart';
import 'stream_view_model.dart';

/// Daftar modul terbit + progres, dipakai layar Modul dan kartu progres.
class ModulListViewModel extends SafeNotifier {
  ModulListViewModel({
    required String uid,
    required ModulRepository moduls,
    required ProgressRepository progress,
  }) {
    listenTo<List<Modul>>(moduls.watchPublishedModuls(), (list) {
      _moduls = list;
      _modulLoaded = true;
      _modulError = false;
      notifyListeners();
    }, (_) {
      _modulError = true;
      notifyListeners();
    });
    listenTo<List<ProgressEntry>>(progress.watchProgress(uid), (list) {
      _progress = {for (final p in list) p.modulId: p};
      _progressLoaded = true;
      _progressError = false;
      notifyListeners();
    }, (_) {
      _progressError = true;
      notifyListeners();
    });
  }

  List<Modul> _moduls = const [];
  bool _modulLoaded = false;
  bool _modulError = false;
  Map<String, ProgressEntry> _progress = const {};
  bool _progressLoaded = false;
  bool _progressError = false;

  List<Modul> get moduls => _moduls;
  bool get modulError => _modulError;
  bool get progressError => _progressError;
  bool get modulLoaded => _modulLoaded;
  bool get progressLoaded => _progressLoaded;

  LoadStatus get status {
    if (_modulError) return LoadStatus.error;
    if (!_modulLoaded) return LoadStatus.loading;
    return _moduls.isEmpty ? LoadStatus.empty : LoadStatus.data;
  }

  bool isCompleted(String modulId) => _progress.containsKey(modulId);

  /// Jumlah modul terbit yang sudah dikerjakan.
  int get completedCount =>
      _moduls.where((m) => _progress.containsKey(m.id)).length;

  /// Nilai kuis terakhir dari seluruh modul terbit, atau `null`.
  int? get latestScore {
    ProgressEntry? latest;
    for (final modul in _moduls) {
      final entry = _progress[modul.id];
      if (entry == null) continue;
      final at = entry.lastAttemptAt;
      final best = latest?.lastAttemptAt;
      if (latest == null ||
          (at != null && (best == null || at.isAfter(best)))) {
        latest = entry;
      }
    }
    return latest?.lastScore;
  }
}
