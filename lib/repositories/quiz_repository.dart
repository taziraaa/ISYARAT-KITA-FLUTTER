import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/soal.dart';
import 'firebase_guard.dart';

/// Soal kuis sebuah modul (`moduls/{id}/soal`).
abstract class QuizRepository {
  /// Soal terurut. Melempar [FormatException] bila ada soal yang formatnya
  /// tidak valid.
  Future<List<Soal>> ambilSoal(String modulId);
}

class FirestoreQuizRepository implements QuizRepository {
  FirestoreQuizRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<List<Soal>> ambilSoal(String modulId) async {
    final snapshot = await guardFuture(
      () => _db.collection('moduls').doc(modulId).collection('soal').get(),
    );

    final soal = [
      for (final doc in snapshot.docs) Soal.fromMap(doc.data(), id: doc.id),
    ]..sort((a, b) {
        final byOrder = a.order.compareTo(b.order);
        return byOrder == 0 ? a.id.compareTo(b.id) : byOrder;
      });
    return soal;
  }
}
