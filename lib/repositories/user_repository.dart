import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Satu-satunya pintu akses ke Firebase Auth dan dokumen `users/{uid}`
/// (termasuk subkoleksi `progress`) untuk lapisan UI.
///
/// Layar tidak boleh memanggil `FirebaseAuth.instance` atau
/// `FirebaseFirestore.instance` secara langsung; semua lewat repository ini
/// supaya mudah diganti dengan fake pada test.
class UserRepository {
  UserRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  // ── Sesi / autentikasi ────────────────────────────────────────────────

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  /// Membuat akun Auth lalu profil `users/{uid}` dengan role `user`.
  /// Bila profil gagal dibuat, akun Auth dibatalkan agar tidak ada akun
  /// tanpa profil, lalu error aslinya dilempar ulang.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    try {
      // Role wajib ada, dibaca oleh CloudAuthGate.
      await _userDoc(user.uid).set({
        'name': name,
        'email': email,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      await user.delete();
      rethrow;
    }
  }

  // ── Profil & progres ──────────────────────────────────────────────────

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchUser(String uid) =>
      _userDoc(uid).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchProgress(String uid) =>
      _userDoc(uid).collection('progress').snapshots();

  Future<void> updateName(String uid, String name) =>
      _userDoc(uid).update({'name': name});
}
