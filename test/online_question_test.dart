import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/screens/cloud_quiz.dart';

void main() {
  group('OnlineQuestion.fromMap', () {
    test('membaca data valid', () {
      final q = OnlineQuestion.fromMap({
        'text': 'Huruf apa ini?',
        'options': ['A', 'B', 'C', 'D'],
        'correct': 2,
      });
      expect(q.text, 'Huruf apa ini?');
      expect(q.options.length, 4);
      expect(q.correct, 2);
    });

    test('menolak jumlah pilihan selain 4', () {
      expect(
        () => OnlineQuestion.fromMap({
          'text': 'x',
          'options': ['A', 'B'],
          'correct': 0
        }),
        throwsFormatException,
      );
    });

    test('menolak indeks jawaban di luar rentang', () {
      expect(
        () => OnlineQuestion.fromMap({
          'text': 'x',
          'options': ['A', 'B', 'C', 'D'],
          'correct': 4
        }),
        throwsFormatException,
      );
    });

    test('menolak teks soal kosong', () {
      expect(
        () => OnlineQuestion.fromMap({
          'text': '  ',
          'options': ['A', 'B', 'C', 'D'],
          'correct': 0
        }),
        throwsFormatException,
      );
    });
  });
}
