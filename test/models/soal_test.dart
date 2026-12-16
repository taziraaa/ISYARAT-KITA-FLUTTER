import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/models/soal.dart';

void main() {
  Map<String, dynamic> valid() => {
        'text': 'Huruf apa ini?',
        'options': ['A', 'B', 'C', 'D'],
        'correct': 2,
      };

  group('Soal.fromMap', () {
    test('membaca data valid', () {
      final q = Soal.fromMap(valid());
      expect(q.text, 'Huruf apa ini?');
      expect(q.options.length, 4);
      expect(q.correct, 2);
    });

    test('menolak jumlah pilihan selain 4', () {
      expect(() => Soal.fromMap({...valid(), 'options': ['A', 'B']}),
          throwsFormatException);
    });

    test('menolak indeks jawaban di luar rentang', () {
      expect(() => Soal.fromMap({...valid(), 'correct': 4}),
          throwsFormatException);
    });

    test('menolak teks soal kosong', () {
      expect(() => Soal.fromMap({...valid(), 'text': '  '}),
          throwsFormatException);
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
        expect(() => Soal.fromMap({...valid(), ...invalid}),
            throwsFormatException);
      }
    });
  });
}
