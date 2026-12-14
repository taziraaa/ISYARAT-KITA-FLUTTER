import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/services/modul_service.dart';

void main() {
  late FakeFirebaseFirestore db;
  late ModulService service;

  setUp(() {
    db = FakeFirebaseFirestore();
    service = ModulService(db: db);
  });

  test('modul baru tersimpan sebagai draft dan dapat dipublikasikan', () async {
    await service.tambahModul(
      title: '  Abjad  ',
      description: '  Materi huruf  ',
    );

    var snapshot = await db.collection('moduls').get();
    expect(snapshot.docs, hasLength(1));
    final doc = snapshot.docs.single;
    expect(doc.data()['title'], 'Abjad');
    expect(doc.data()['description'], 'Materi huruf');
    expect(doc.data()['published'], isFalse);
    expect(ModulService.isPublished(doc.data()), isFalse);

    await service.ubahPublikasi(id: doc.id, published: true);
    snapshot = await db.collection('moduls').get();
    expect(ModulService.isPublished(snapshot.docs.single.data()), isTrue);

    await service.ubahModul(
      id: doc.id,
      title: 'Abjad A-Z',
      description: 'Pengenalan abjad',
    );
    final reopened = ModulService(db: db);
    final saved = (await reopened.getModuls().first).docs.single.data();
    expect(saved['title'], 'Abjad A-Z');
    expect(saved['description'], 'Pengenalan abjad');
    expect(saved['published'], isTrue);
  });

  test('modul lama tanpa status tetap publik', () {
    expect(ModulService.isPublished({'title': 'Modul lama'}), isTrue);
    expect(ModulService.isPublished({'published': false}), isFalse);
  });

  test('menghapus modul juga menghapus subkoleksi materi dan soal', () async {
    final module = db.collection('moduls').doc('modul-test');
    await module.set({'title': 'Uji', 'published': true});
    await module.collection('materi').doc('materi-01').set({'body': 'Teks'});
    await module.collection('soal').doc('soal-01').set({'text': 'Soal'});

    await service.hapusModul(module.id);

    expect((await module.get()).exists, isFalse);
    expect((await module.collection('materi').get()).docs, isEmpty);
    expect((await module.collection('soal').get()).docs, isEmpty);
  });
}
