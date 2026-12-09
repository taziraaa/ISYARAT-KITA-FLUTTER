import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProgressService {
  ProgressService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  Future<void> simpanNilai({
    required String modulId,
    required int nilai,
    required int jumlahSoal,
  }) async {
      final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    if (nilai < 0 || nilai > 100 || jumlahSoal <= 0) {
      throw Exception('Data nilai tidak valid.');
    }

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc(modulId)
        .set({
      'lastScore': nilai,
      'totalQuestions': jumlahSoal,
      'lastAttemptAt': FieldValue.serverTimestamp(),
    });
  }
}
