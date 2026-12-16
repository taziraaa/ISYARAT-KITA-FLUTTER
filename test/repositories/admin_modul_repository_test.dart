import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/models/app_exception.dart';
import 'package:isyarat_kita/models/modul_draft.dart';
import 'package:isyarat_kita/repositories/admin_modul_repository.dart';
import 'package:isyarat_kita/repositories/admin_repository.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FirestoreAdminModulRepository repo;

  setUp(() async {
    db = FakeFirebaseFirestore();
    repo = FirestoreAdminModulRepository(db: db);
    await db.collection('moduls').doc('modul-01').set({'title': 'Lama'});
  });

  test('modul baru tersimpan sebagai draft, bisa diterbitkan dan diubah',
      () async {
    await repo.tambahModul(title: '  Abjad  ', description: '  Materi huruf  ');

    final snap = await db.collection('moduls').get();
    final baru = snap.docs.firstWhere((d) => d.id != 'modul-01');
    expect(baru.data()['title'], 'Abjad');
    expect(baru.data()['description'], 'Materi huruf');
    expect(baru.data()['published'], isFalse);
    expect(baru.data()['order'], 2);

    await repo.setPublished(baru.id, true);
    await repo.ubahModul(
        id: baru.id, title: 'Abjad A-Z', description: 'Pengenalan abjad');

    final saved = (await db.collection('moduls').doc(baru.id).get()).data()!;
    expect(saved['title'], 'Abjad A-Z');
    expect(saved['published'], isTrue);
  });

  test('hapusModul juga menghapus subkoleksi materi dan soal', () async {
    final module = db.collection('moduls').doc('modul-test');
    await module.set({'title': 'Uji', 'published': true});
    await module.collection('materi').doc('materi-01').set({'body': 'Teks'});
    await module.collection('soal').doc('soal-01').set({'text': 'Soal'});

    await repo.hapusModul(module.id);

    expect((await module.get()).exists, isFalse);
    expect((await module.collection('materi').get()).docs, isEmpty);
    expect((await module.collection('soal').get()).docs, isEmpty);
  });

  test('gambar materi dan soal tersimpan', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    final modul = ModulDraft('Media', materi: [
      MateriDraft('Judul', 'Isi', images: [bytes])
    ], quiz: [
      SoalDraft(
          'Soal?',
          [OptionDraft('A'), OptionDraft('B'), OptionDraft('C'), OptionDraft('D')],
          image: bytes)
    ]);
    await repo.simpanDraft('modul-01', modul);
    final result = await repo.ambilDraft('modul-01');
    expect(result.materi.single.images.single, bytes);
    expect(result.quiz.single.image, bytes);
  });

  test('simpanDraft menolak judul kosong', () async {
    await expectLater(
      repo.simpanDraft('modul-01', ModulDraft('  ')),
      throwsA(isA<ModulValidationException>()),
    );
  });

  test('simpanDraft menolak soal yang pilihannya bukan 4', () async {
    final modul = ModulDraft('Abjad')
      ..quiz.add(SoalDraft('Soal?', [OptionDraft('A'), OptionDraft('B')]));
    await expectLater(
      repo.simpanDraft('modul-01', modul),
      throwsA(isA<ModulValidationException>()),
    );
  });

  test('simpan lalu ambil kembali memberi data yang sama', () async {
    final modul = ModulDraft('Abjad A-Z')
      ..materi.add(MateriDraft('Huruf A', 'Cara isyarat A',
          assetPath: 'assets/images/J.mp4'))
      ..quiz.add(SoalDraft(
        'Huruf apa?',
        [OptionDraft('A'), OptionDraft('B'), OptionDraft('C'), OptionDraft('D')],
        correct: 1,
      ));

    await repo.simpanDraft('modul-01', modul);
    final hasil = await repo.ambilDraft('modul-01');

    expect(hasil.title, 'Abjad A-Z');
    expect(hasil.materi.single.assetPath, 'assets/images/J.mp4');
    expect(hasil.quiz.single.correct, 1);
  });

  test('ambilDraft pada modul yang tidak ada melempar not-found', () async {
    await expectLater(
      repo.ambilDraft('hilang'),
      throwsA(isA<AppException>().having((e) => e.code, 'code', 'not-found')),
    );
  });

  test('AdminRepository.hitungIsi menghitung materi dan soal', () async {
    final ref = db.collection('moduls').doc('modul-01');
    await ref.collection('materi').doc('a').set({'title': 'a'});
    await ref.collection('soal').doc('a').set({'text': 'a'});
    await ref.collection('soal').doc('b').set({'text': 'b'});

    final counts = await FirestoreAdminRepository(db: db).hitungIsi('modul-01');
    expect(counts.materi, 1);
    expect(counts.soal, 2);
  });
}
