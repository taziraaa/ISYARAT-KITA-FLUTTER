import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/repositories/modul_repository.dart';

void main() {
  late FakeFirebaseFirestore db;
  late FirestoreModulRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = FirestoreModulRepository(db: db);
  });

  test('watchPublishedModuls menyaring draft dan mengurutkan', () async {
    await db.collection('moduls').doc('b').set({'title': 'B', 'order': 2});
    await db.collection('moduls').doc('a').set({'title': 'A', 'order': 1});
    await db
        .collection('moduls')
        .doc('d')
        .set({'title': 'Draft', 'order': 0, 'published': false});

    final list = await repo.watchPublishedModuls().first;
    expect(list.map((m) => m.id), ['a', 'b']);

    final all = await repo.watchAllModuls().first;
    expect(all.map((m) => m.id), ['d', 'a', 'b']);
  });

  test('watchModul mengembalikan model, atau null bila tidak ada', () async {
    await db.collection('moduls').doc('m1').set({'title': 'Dasar'});
    expect((await repo.watchModul('m1').first)!.title, 'Dasar');
    expect(await repo.watchModul('nope').first, isNull);
  });

  test('watchMateri mengurutkan berdasarkan order dan nomor pada ID', () async {
    final ref = db.collection('moduls').doc('m1').collection('materi');
    await ref.doc('materi-10').set({'title': 'Sepuluh', 'body': ''});
    await ref.doc('materi-2').set({'title': 'Dua', 'body': ''});
    await ref.doc('x').set({'title': 'Satu', 'body': '', 'order': 1});

    final hasil = await repo.watchMateri('m1').first;
    expect(hasil.items.map((m) => m.title), ['Satu', 'Dua', 'Sepuluh']);
  });
}
