import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/services/progress_service.dart';

void main() {
  test('simpanNilai menulis ke users/{uid}/progress/{modulId}', () async {
    final db = FakeFirebaseFirestore();
    final auth =
        MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1'));
    final service = ProgressService(db: db, auth: auth);

    await service.simpanNilai(modulId: 'modul-01', nilai: 80, jumlahSoal: 5);

    final doc = await db
        .collection('users')
        .doc('u1')
        .collection('progress')
        .doc('modul-01')
        .get();
    expect(doc.exists, isTrue);
    expect(doc.data()!['lastScore'], 80);
    expect(doc.data()!['totalQuestions'], 5);
  });

  test('gagal jika pengguna belum login', () {
    final service = ProgressService(
      db: FakeFirebaseFirestore(),
      auth: MockFirebaseAuth(signedIn: false),
    );
    expect(
      () => service.simpanNilai(modulId: 'm', nilai: 50, jumlahSoal: 2),
      throwsException,
    );
  });

  test('menolak nilai di luar 0-100', () {
    final service = ProgressService(
      db: FakeFirebaseFirestore(),
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1')),
    );
    expect(
      () => service.simpanNilai(modulId: 'm', nilai: 150, jumlahSoal: 2),
      throwsException,
    );
  });
}
