import '../models/app_exception.dart';
import '../models/app_user.dart';
import '../repositories/user_repository.dart';
import 'load_status.dart';
import 'stream_view_model.dart';

class ProfileViewModel extends SafeNotifier {
  ProfileViewModel({required String uid, required UserRepository users})
      : _uid = uid,
        _users = users {
    listenTo<AppUser?>(users.watchUser(uid), (u) {
      _user = u;
      _loaded = true;
      _error = false;
      notifyListeners();
    }, (_) {
      _error = true;
      notifyListeners();
    });
  }

  final String _uid;
  final UserRepository _users;

  AppUser? _user;
  bool _loaded = false;
  bool _error = false;

  AppUser? get user => _user;
  String get name => _user?.name ?? '';
  String get email => _user?.email ?? '';

  LoadStatus get status {
    if (_error) return LoadStatus.error;
    if (!_loaded) return LoadStatus.loading;
    return _user == null ? LoadStatus.empty : LoadStatus.data;
  }

  /// Melempar [AppException] saat gagal.
  Future<void> updateName(String name) => _users.updateName(_uid, name.trim());
}
