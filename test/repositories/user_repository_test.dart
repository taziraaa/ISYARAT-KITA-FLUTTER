import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/repositories/auth_repository.dart';
import 'package:isyarat_kita/repositories/user_repository.dart';

void main() {
  test('createProfile membuat users/{uid} dengan role user', () async {
    final db = FakeFirebaseFirestore();
    final repo = FirestoreUserRepository(db: db);

    await repo.createProfile(uid: 'u1', name: 'Sari', email: 'sari@mail.com');

    final doc = await db.collection('users').doc('u1').get();
    expect(doc.data()!['name'], 'Sari');
    expect(doc.data()!['email'], 'sari@mail.com');
    expect(doc.data()!['role'], 'user');
  });

  test('watchUser mengembalikan model dan updateName memperbarui nama',
      () async {
    final db = FakeFirebaseFirestore();
    await db
        .collection('users')
        .doc('u1')
        .set({'name': 'Lama', 'email': 'a@b.c', 'role': 'user'});
    final repo = FirestoreUserRepository(db: db);

    await repo.updateName('u1', 'Baru');

    final user = await repo.watchUser('u1').first;
    expect(user!.name, 'Baru');
    expect(user.isUser, isTrue);
  });

  test('watchUser memberi null bila dokumen belum ada', () async {
    final repo = FirestoreUserRepository(db: FakeFirebaseFirestore());
    expect(await repo.watchUser('tidak-ada').first, isNull);
  });

  test('AuthRepository: createAccount, signOut, signIn', () async {
    final auth = MockFirebaseAuth();
    final repo = FirebaseAuthRepository(auth: auth);
    expect(repo.currentUid, isNull);

    final uid =
        await repo.createAccount(email: 'sari@mail.com', password: 'rahasia1');
    expect(repo.currentUid, uid);

    await repo.signOut();
    expect(repo.currentUid, isNull);

    await repo.signIn(email: 'sari@mail.com', password: 'rahasia1');
    expect(repo.currentUid, uid);
  });
}
