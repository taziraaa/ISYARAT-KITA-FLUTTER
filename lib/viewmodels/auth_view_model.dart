import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_exception.dart';
import '../models/app_user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';

/// Status sesi login dan profil pengguna yang sedang aktif.
enum SessionStatus {
  /// Menunggu Firebase Auth.
  checking,

  /// Gagal memeriksa sesi.
  authError,

  /// Belum login.
  signedOut,

  /// Login, menunggu profil dibaca.
  loadingProfile,

  /// Profil gagal dibaca.
  profileError,

  /// Login dan profil tersedia (lihat [AuthViewModel.user]).
  signedIn,
}

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required AuthRepository auth,
    required UserRepository users,
  })  : _auth = auth,
        _users = users {
    _authSub = _auth.authStateChanges().listen(
      _onAuth,
      onError: (_) {
        _status = SessionStatus.authError;
        notifyListeners();
      },
    );
  }

  final AuthRepository _auth;
  final UserRepository _users;

  StreamSubscription<String?>? _authSub;
  StreamSubscription<AppUser?>? _userSub;

  SessionStatus _status = SessionStatus.checking;
  String? _uid;
  AppUser? _user;
  bool _disposed = false;

  SessionStatus get status => _status;
  String? get uid => _uid;

  /// Profil; `null` bila dokumen belum ada atau belum terbaca.
  AppUser? get user => _user;

  /// Email untuk ditampilkan: dari profil, atau dari akun Auth bila
  /// dokumen profil tidak punya field `email` (mis. akun admin buatan manual).
  String get email {
    final fromProfile = _user?.email ?? '';
    if (fromProfile.isNotEmpty) return fromProfile;
    return _auth.currentEmail ?? '';
  }

  void _onAuth(String? uid) {
    _userSub?.cancel();
    _userSub = null;
    _uid = uid;
    _user = null;

    if (uid == null) {
      _status = SessionStatus.signedOut;
      notifyListeners();
      return;
    }

    _status = SessionStatus.loadingProfile;
    notifyListeners();
    _userSub = _users.watchUser(uid).listen(
      (user) {
        _user = user;
        _status = SessionStatus.signedIn;
        notifyListeners();
      },
      onError: (_) {
        _status = SessionStatus.profileError;
        notifyListeners();
      },
    );
  }

  /// Melempar [AppException] saat gagal.
  Future<void> signIn(String email, String password) =>
      _auth.signIn(email: email.trim(), password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordReset(email.trim());

  /// Membuat akun lalu profilnya. Bila profil gagal dibuat, akun dihapus
  /// kembali supaya tidak ada akun tanpa profil.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final uid =
        await _auth.createAccount(email: cleanEmail, password: password);
    try {
      await _users.createProfile(
        uid: uid,
        name: name.trim(),
        email: cleanEmail,
      );
    } catch (e) {
      try {
        await _auth.deleteCurrentAccount();
      } catch (_) {}
      // `message` menyimpan kode asli penyebab kegagalan profil.
      throw AppException(
        'profile-failed',
        e is AppException ? e.code : 'unknown',
      );
    }
  }

  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _disposed = true;
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}
