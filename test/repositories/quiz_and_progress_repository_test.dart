import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/repositories/progress_repository.dart';
import 'package:isyarat_kita/repositories/quiz_repository.dart';

void main() {
  Map<String, dynamic> question(String text) => {
        'text': text,
        'options': ['A', 'B', 'C', 'D'],
        'correct': 0,
      };

  group('QuizRepository', () {
    test('mengurutkan soal berdasarkan order dan ID lama', () async {
      final db = FakeFirebaseFirestore();
      final ref = db.collection('moduls').doc('m').collection('soal');
      await ref.doc('soal-10').set(question('Sepuluh'));
      await ref.doc('soal-2').set(question('Dua'));
      await ref.doc('custom').set({...question('Satu'), 'order': 1});

      final result = await FirestoreQuizRepository(db: db).ambilSoal('m');
      expect(result.map((q) => q.text), ['Satu', 'Dua', 'Sepuluh']);
    });

    test('modul kosong mengembalikan daftar kosong', () async {
      final repo = FirestoreQuizRepository(db: FakeFirebaseFirestore());
      expect(await repo.ambilSoal('m'), isEmpty);
    });

    test('soal berformat salah melempar FormatException', () async {
      final db = FakeFirebaseFirestore();
      await db
          .collection('moduls')
          .doc('m')
          .collection('soal')
          .doc('soal-01')
          .set({...question('x'), 'correct': 9});
      await expectLater(
        FirestoreQuizRepository(db: db).ambilSoal('m'),
        throwsFormatException,
      );
    });
  });

  group('ProgressRepository', () {
    test('simpanNilai menulis ke users/{uid}/progress/{modulId}', () async {
      final db = FakeFirebaseFirestore();
      final repo = FirestoreProgressRepository(db: db);

      await repo.simpanNilai(
          uid: 'u1', modulId: 'modul-01', nilai: 80, jumlahSoal: 5);

      final doc = await db
          .collection('users')
          .doc('u1')
          .collection('progress')
          .doc('modul-01')
          .get();
      expect(doc.data()!['lastScore'], 80);
      expect(doc.data()!['totalQuestions'], 5);
    });

    test('menolak nilai di luar 0-100', () {
      final repo = FirestoreProgressRepository(db: FakeFirebaseFirestore());
      expect(
        () => repo.simpanNilai(uid: 'u', modulId: 'm', nilai: 150, jumlahSoal: 2),
        throwsException,
      );
    });

    test('watchProgress mengembalikan model dan mengabaikan data tanpa skor',
        () async {
      final db = FakeFirebaseFirestore();
      final col = db.collection('users').doc('u1').collection('progress');
      await col.doc('a').set({
        'lastScore': 70,
        'totalQuestions': 4,
        'lastAttemptAt': Timestamp.fromDate(DateTime(2026, 1, 2)),
      });
      await col.doc('b').set({'totalQuestions': 3});

      final list =
          await FirestoreProgressRepository(db: db).watchProgress('u1').first;
      expect(list.single.modulId, 'a');
      expect(list.single.lastAttemptAt, DateTime(2026, 1, 2));
    });
  });
}
