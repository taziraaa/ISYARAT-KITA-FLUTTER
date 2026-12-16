import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/models/modul.dart';
import 'package:isyarat_kita/models/progress_entry.dart';

void main() {
  test('modul lama tanpa status tetap terbit', () {
    expect(Modul.fromMap('x', {'title': 'Lama'}).published, isTrue);
    expect(Modul.fromMap('x', {'published': false}).published, isFalse);
  });

  test('urutan memakai order, lalu nomor pada ID bawaan', () {
    expect(Modul.fromMap('a', {'order': 3}).order, 3);
    expect(Modul.fromMap('modul-02', {}).order, 2);
    expect(Modul.fromMap('acak', {}).order, Modul.unordered);
  });

  test('compare mengurutkan berdasarkan order lalu judul', () {
    final list = [
      Modul.fromMap('b', {'order': 2, 'title': 'B'}),
      Modul.fromMap('c', {'order': 1, 'title': 'z'}),
      Modul.fromMap('a', {'order': 1, 'title': 'A'}),
    ]..sort(Modul.compare);
    expect(list.map((m) => m.id), ['a', 'c', 'b']);
  });

  test('cover kosong dianggap tidak ada, isBuiltin mengenali ID bawaan', () {
    expect(Modul.fromMap('x', {'coverAsset': '  '}).coverAsset, isNull);
    expect(Modul.fromMap('modul-01', {}).isBuiltin, isTrue);
    expect(Modul.fromMap('custom', {}).isBuiltin, isFalse);
  });

  test('ProgressEntry.tryParse butuh lastScore numerik', () {
    expect(ProgressEntry.tryParse('m', {'totalQuestions': 5}), isNull);
    final e = ProgressEntry.tryParse('m', {'lastScore': 80, 'totalQuestions': 5});
    expect(e!.lastScore, 80);
    expect(e.totalQuestions, 5);
  });
}
