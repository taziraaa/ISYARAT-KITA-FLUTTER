import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_guard.dart';

/// Sesi login. Tidak membocorkan tipe `User` milik Firebase.
abstract class AuthRepository {
  /// UID pengguna yang sedang login, atau `null`.
  String? get currentUid;

  /// Email akun yang sedang login (dari Firebase Auth), atau `null`.
  String? get currentEmail;

  /// Emit UID saat login dan `null` saat logout.
  Stream<String?> authStateChanges();

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);

  /// Membuat akun Auth baru dan mengembalikan UID-nya.
  Future<String> createAccount({
    required String email,
    required String password,
  });

  /// Menghapus akun yang sedang login (untuk membatalkan pendaftaran
  /// yang profilnya gagal dibuat).
  Future<void> deleteCurrentAccount();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  String? get currentUid => _auth.currentUser?.uid;
  @override
  String? get currentEmail => _auth.currentUser?.email;
  @override
  Stream<String?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user?.uid).guarded();

  @override
  Future<void> signIn({required String email, required String password}) =>
      guardFuture<void>(() async {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      });

  @override
  Future<void> signOut() => guardFuture<void>(() => _auth.signOut());

  @override
  Future<void> sendPasswordReset(String email) => guardFuture<void>(
        () => _auth.sendPasswordResetEmail(email: email),
      );

  @override
  Future<String> createAccount({
    required String email,
    required String password,
  }) =>
      guardFuture<String>(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        return credential.user!.uid;
      });

  @override
  Future<void> deleteCurrentAccount() => guardFuture<void>(() async {
        await _auth.currentUser?.delete();
      });
}
