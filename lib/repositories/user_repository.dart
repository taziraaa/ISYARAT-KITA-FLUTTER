import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import 'firebase_guard.dart';

/// Profil pengguna (`users/{uid}`).
abstract class UserRepository {
  /// Emit profil, atau `null` bila dokumen belum ada.
  Stream<AppUser?> watchUser(String uid);

  /// Membuat profil baru dengan role `user`.
  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
  });

  Future<void> updateName(String uid, String name);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  @override
  Stream<AppUser?> watchUser(String uid) => _doc(uid).snapshots().map((snap) {
        final data = snap.data();
        return data == null ? null : AppUser.fromMap(uid, data);
      }).guarded();

  @override
  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
  }) =>
      guardFuture<void>(() => _doc(uid).set({
            'name': name,
            'email': email,
            'role': 'user',
            'createdAt': FieldValue.serverTimestamp(),
          }));

  @override
  Future<void> updateName(String uid, String name) =>
      guardFuture<void>(() => _doc(uid).update({'name': name}));
}
