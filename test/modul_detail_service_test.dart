import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/admin/admin_data.dart';
// ignore: unused_import
import 'package:isyarat_kita/data.dart';
import 'package:isyarat_kita/services/modul_detail_service.dart';

void main() {
  late FakeFirebaseFirestore db;
  late ModulDetailService service;

  setUp(() async {
    db = FakeFirebaseFirestore();
    service = ModulDetailService(db: db);
    await db.collection('moduls').doc('modul-01').set({'title': 'Lama'});
  });

  test('simpanModul menolak judul kosong', () {
    expect(() => service.simpanModul('modul-01', Modul('  ')),
        throwsException);
  });

  test('simpanModul menolak soal yang pilihannya bukan 4', () {
    final modul = Modul('Abjad');
    modul.quiz.add(Question('Soal?', [Option('A'), Option('B')]));
    expect(() => service.simpanModul('modul-01', modul), throwsException);
  });

  test('simpan lalu ambil kembali memberi data yang sama', () async {
    final modul = Modul('Abjad A-Z');
    modul.materi.add(Materi('Huruf A', 'Cara isyarat A'));
    modul.quiz.add(Question(
      'Huruf apa?',
      [Option('A'), Option('B'), Option('C'), Option('D')],
      correct: 1,
    ));

    await service.simpanModul('modul-01', modul);
    final hasil = await service.ambilModul('modul-01');

    expect(hasil.title, 'Abjad A-Z');
    expect(hasil.materi.length, 1);
    expect(hasil.quiz.single.correct, 1);
  });
}