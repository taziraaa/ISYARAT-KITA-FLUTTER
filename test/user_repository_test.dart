import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/repositories/user_repository.dart';
import 'package:isyarat_kita/services/modul_service.dart';

void main() {
  test('register membuat profil users/{uid} dengan role user', () async {
    final db = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth();
    final repo = UserRepository(db: db, auth: auth);

    await repo.register(name: 'Sari', email: 'sari@mail.com', password: 'rahasia1');

    final uid = auth.currentUser!.uid;
    final doc = await db.collection('users').doc(uid).get();
    expect(doc.data()!['name'], 'Sari');
    expect(doc.data()!['email'], 'sari@mail.com');
    expect(doc.data()!['role'], 'user');
  });

  test('watchUser dan updateName memperbarui nama profil', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('u1').set({'name': 'Lama', 'role': 'user'});
    final repo = UserRepository(
      db: db,
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1')),
    );

    await repo.updateName('u1', 'Baru');

    final snap = await repo.watchUser('u1').first;
    expect(snap.data()!['name'], 'Baru');
  });

  test('watchProgress membaca subkoleksi progress milik user', () async {
    final db = FakeFirebaseFirestore();
    await db
        .collection('users')
        .doc('u1')
        .collection('progress')
        .doc('modul-01')
        .set({'lastScore': 80, 'totalQuestions': 5});
    final repo = UserRepository(db: db, auth: MockFirebaseAuth());

    final snap = await repo.watchProgress('u1').first;
    expect(snap.docs.single.id, 'modul-01');
    expect(snap.docs.single.data()['lastScore'], 80);
  });

  test('currentUser null saat belum login, terisi setelah signIn', () async {
    final auth = MockFirebaseAuth(
      mockUser: MockUser(uid: 'u1', email: 'a@b.com'),
    );
    final repo = UserRepository(db: FakeFirebaseFirestore(), auth: auth);
    expect(repo.currentUser, isNull);

    await repo.signIn(email: 'a@b.com', password: 'apa-saja');
    expect(repo.currentUser?.uid, 'u1');

    await repo.signOut();
    expect(repo.currentUser, isNull);
  });

  test('ModulService.watchModul dan watchMateri membaca data modul', () async {
    final db = FakeFirebaseFirestore();
    await db.collection('moduls').doc('m1').set({'title': 'Dasar'});
    await db
        .collection('moduls')
        .doc('m1')
        .collection('materi')
        .doc('a')
        .set({'title': 'Materi A'});
    final service = ModulService(db: db);

    expect((await service.watchModul('m1').first).data()!['title'], 'Dasar');
    expect((await service.watchMateri('m1').first).docs.length, 1);
  });
}
