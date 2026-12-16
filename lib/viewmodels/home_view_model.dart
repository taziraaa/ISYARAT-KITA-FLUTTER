import '../models/app_user.dart';
import '../models/modul.dart';
import '../models/progress_entry.dart';
import '../repositories/modul_repository.dart';
import '../repositories/progress_repository.dart';
import '../repositories/user_repository.dart';
import 'load_status.dart';
import 'stream_view_model.dart';

/// Data beranda: nama pengguna, modul terbit, dan progres belajar.
class HomeViewModel extends SafeNotifier {
  HomeViewModel({
    required String uid,
    required UserRepository users,
    required ModulRepository moduls,
    required ProgressRepository progress,
  }) {
    listenTo<AppUser?>(users.watchUser(uid), (u) {
      _user = u;
      _userLoaded = true;
      _userError = false;
      notifyListeners();
    }, (_) {
      _userError = true;
      notifyListeners();
    });
    listenTo<List<Modul>>(moduls.watchPublishedModuls(), (list) {
      _moduls = [...list]..sort((a, b) {
          if (a.isBuiltin != b.isBuiltin) return a.isBuiltin ? -1 : 1;
          return Modul.compare(a, b);
        });
      _modulLoaded = true;
      _modulError = false;
      notifyListeners();
    }, (_) {
      _modulError = true;
      notifyListeners();
    });
    listenTo<List<ProgressEntry>>(progress.watchProgress(uid), (list) {
      _progress = list;
      _progressLoaded = true;
      _progressError = false;
      notifyListeners();
    }, (_) {
      _progressError = true;
      notifyListeners();
    });
  }

  AppUser? _user;
  bool _userLoaded = false;
  bool _userError = false;
  List<Modul> _moduls = const [];
  bool _modulLoaded = false;
  bool _modulError = false;
  List<ProgressEntry> _progress = const [];
  bool _progressLoaded = false;
  bool _progressError = false;

  String get firstName => _user?.firstName ?? 'Pengguna';
  bool get userError => _userError;
  bool get userLoaded => _userLoaded;

  List<Modul> get moduls => _moduls;
  bool get modulError => _modulError;
  bool get progressError => _progressError;

  LoadStatus get modulStatus {
    if (_modulError) return LoadStatus.error;
    if (!_modulLoaded) return LoadStatus.loading;
    return _moduls.isEmpty ? LoadStatus.empty : LoadStatus.data;
  }

  /// ID modul yang sudah pernah dikerjakan kuisnya.
  Set<String> get completedIds => {for (final p in _progress) p.modulId};

  bool get progressLoaded => _progressLoaded;
}
