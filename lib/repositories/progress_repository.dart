import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/progress_entry.dart';
import 'firebase_guard.dart';

/// Hasil kuis per modul (`users/{uid}/progress/{modulId}`).
abstract class ProgressRepository {
  /// Hanya modul yang sudah punya `lastScore` yang ikut dikembalikan.
  Stream<List<ProgressEntry>> watchProgress(String uid);

  Future<void> simpanNilai({
    required String uid,
    required String modulId,
    required int nilai,
    required int jumlahSoal,
  });
}

class FirestoreProgressRepository implements ProgressRepository {
  FirestoreProgressRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('progress');

  @override
  Stream<List<ProgressEntry>> watchProgress(String uid) =>
      _col(uid).snapshots().map((snap) {
        final entries = <ProgressEntry>[];
        for (final doc in snap.docs) {
          final data = Map<String, dynamic>.of(doc.data());
          final at = data['lastAttemptAt'];
          if (at is Timestamp) data['lastAttemptAt'] = at.toDate();
          final entry = ProgressEntry.tryParse(doc.id, data);
          if (entry != null) entries.add(entry);
        }
        return entries;
      }).guarded();

  @override
  Future<void> simpanNilai({
    required String uid,
    required String modulId,
    required int nilai,
    required int jumlahSoal,
  }) {
    if (nilai < 0 || nilai > 100 || jumlahSoal <= 0) {
      throw Exception('Data nilai tidak valid.');
    }
    return guardFuture<void>(() => _col(uid).doc(modulId).set({
          'lastScore': nilai,
          'totalQuestions': jumlahSoal,
          'lastAttemptAt': FieldValue.serverTimestamp(),
        }));
  }
}
