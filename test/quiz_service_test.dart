import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/services/quiz_service.dart';

void main() {
  Map<String, dynamic> question(String text) => {
        'text': text,
        'options': ['A', 'B', 'C', 'D'],
        'correct': 0,
      };
  test('mengurutkan soal berdasarkan order dan ID lama', () async {
    final db = FakeFirebaseFirestore();
    final ref = db.collection('moduls').doc('m').collection('soal');
    await ref.doc('soal-10').set(question('Sepuluh'));
    await ref.doc('soal-2').set(question('Dua'));
    await ref.doc('custom').set({...question('Satu'), 'order': 1});
    final result = await QuizService(db: db).ambilSoal('m');
    expect(result.map((q) => q.text), ['Satu', 'Dua', 'Sepuluh']);
  });
  test('modul kosong mengembalikan daftar kosong', () async {
    expect(
        await QuizService(db: FakeFirebaseFirestore()).ambilSoal('m'), isEmpty);
  });
  test('menolak tipe data salah dan indeks pecahan', () {
    for (final invalid in [
      {'correct': 1.5},
      {'correct': '1'},
      {
        'options': [1, 2, 3, 4]
      },
      {
        'options': ['A', '', 'C', 'D']
      },
      {'text': 123},
    ]) {
      expect(() => OnlineQuestion.fromMap({...question('Soal'), ...invalid}),
          throwsFormatException);
    }
  });
}
