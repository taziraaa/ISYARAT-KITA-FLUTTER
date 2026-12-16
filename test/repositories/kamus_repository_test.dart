import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/repositories/kamus_repository.dart';

void main() {
  test('simpan, ganti nama, lalu hapus entri kamus', () async {
    final db = FakeFirebaseFirestore();
    final repo = FirestoreKamusRepository(db: db);
    final bytes = Uint8List.fromList(List.generate(8, (i) => i));

    await repo.simpan('Apel', bytes);
    expect((await db.collection('kamus').doc('apel').get()).exists, isTrue);

    await repo.simpan('Jeruk', bytes, keyLama: 'Apel');
    expect((await db.collection('kamus').doc('apel').get()).exists, isFalse);
    expect((await db.collection('kamus').doc('jeruk').get()).exists, isTrue);

    await repo.hapus('Jeruk');
    expect((await db.collection('kamus').get()).docs, isEmpty);
  });
}
