import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/models/app_exception.dart';
import 'package:isyarat_kita/models/app_user.dart';
import 'package:isyarat_kita/models/kamus_entry.dart';
import 'package:isyarat_kita/models/materi.dart';
import 'package:isyarat_kita/models/modul.dart';
import 'package:isyarat_kita/viewmodels/auth_view_model.dart';
import 'package:isyarat_kita/viewmodels/error_messages.dart';
import 'package:isyarat_kita/viewmodels/kamus_view_model.dart';
import 'package:isyarat_kita/viewmodels/lesson_view_model.dart';
import 'package:isyarat_kita/viewmodels/load_status.dart';
import 'package:isyarat_kita/viewmodels/profile_view_model.dart';

import '../helpers/fakes.dart';

Future<void> settle() => Future<void>.delayed(Duration.zero);

class FailingProfileUsers extends FakeUserRepository {
  @override
  Future<void> createProfile(
          {required String uid, required String name, required String email}) =>
      throw const AppException('permission-denied');
}

void main() {
  group('AuthViewModel', () {
    test('status mengikuti login, profil, dan logout', () async {
      final auth = FakeAuthRepository();
      final users = FakeUserRepository();
      final vm = AuthViewModel(auth: auth, users: users);
      expect(vm.status, SessionStatus.checking);

      auth.controller.add(null);
      await settle();
      expect(vm.status, SessionStatus.signedOut);

      auth.controller.add('u1');
      await settle();
      expect(vm.status, SessionStatus.loadingProfile);

      users.controller.add(const AppUser(
          uid: 'u1', name: 'Sari', email: 'a@b.c', role: 'admin'));
      await settle();
      expect(vm.status, SessionStatus.signedIn);
      expect(vm.user!.isAdmin, isTrue);

      await vm.signOut();
      await settle();
      expect(vm.status, SessionStatus.signedOut);
      expect(vm.user, isNull);
      vm.dispose();
    });

    test('error auth dan error profil punya status sendiri', () async {
      final auth = FakeAuthRepository();
      final users = FakeUserRepository();
      final vm = AuthViewModel(auth: auth, users: users);
      auth.controller.add('u1');
      await settle();
      users.controller.addError(Exception('x'));
      await settle();
      expect(vm.status, SessionStatus.profileError);

      auth.controller.addError(Exception('y'));
      await settle();
      expect(vm.status, SessionStatus.authError);
      vm.dispose();
    });

    test('register menghapus akun bila profil gagal dibuat', () async {
      final auth = FakeAuthRepository();
      final vm = AuthViewModel(auth: auth, users: FailingProfileUsers());

      await expectLater(
        vm.register(name: 'S', email: 'a@b.c', password: 'abc123'),
        throwsA(isA<AppException>()
            .having((e) => e.code, 'code', 'profile-failed')
            .having((e) => e.message, 'message', 'permission-denied')),
      );
      expect(auth.deleted, isTrue);
      vm.dispose();
    });
  });

  test('ProfileViewModel membaca profil dan memperbarui nama', () async {
    final users = FakeUserRepository();
    final vm = ProfileViewModel(uid: 'u1', users: users);
    expect(vm.status, LoadStatus.loading);

    users.controller.add(
        const AppUser(uid: 'u1', name: 'Lama', email: 'a@b.c', role: 'user'));
    await settle();
    expect(vm.status, LoadStatus.data);
    expect(vm.email, 'a@b.c');

    await vm.updateName('  Baru  ');
    expect(users.names, ['Baru']);
    vm.dispose();
  });

  group('LessonViewModel', () {
    test('modul belum terbit berstatus empty dan notPublished', () async {
      final repo = FakeModulRepository();
      final vm = LessonViewModel(modulId: 'm', moduls: repo);
      repo.one.add(const Modul(id: 'm', title: 'T', published: false));
      repo.materi.add(const DaftarMateri([]));
      await settle();
      expect(vm.notPublished, isTrue);
      expect(vm.status, LoadStatus.empty);
      vm.dispose();
    });

    test('modul tidak ada ditandai modulMissing', () async {
      final repo = FakeModulRepository();
      final vm = LessonViewModel(modulId: 'm', moduls: repo);
      repo.one.add(null);
      await settle();
      expect(vm.modulMissing, isTrue);
      vm.dispose();
    });

    test('error materi menghasilkan status error', () async {
      final repo = FakeModulRepository();
      final vm = LessonViewModel(modulId: 'm', moduls: repo);
      repo.one.add(const Modul(id: 'm', title: 'T'));
      repo.materi.addError(Exception('boom'));
      await settle();
      expect(vm.status, LoadStatus.error);
      vm.dispose();
    });
  });

  group('KamusViewModel', () {
    test('menggabungkan aset bawaan dengan unggahan admin', () async {
      final repo = FakeKamusRepository();
      final vm = KamusViewModel(repo)..start();
      expect(vm.assets.where((a) => a.isLetter), hasLength(26));

      repo.controller.add([
        const KamusEntry('Apel', bytes: null),
        const KamusEntry('a', bytes: null), // menimpa huruf A bawaan
      ]);
      await settle();

      expect(vm.assets.where((a) => a.isLetter), hasLength(26));
      expect(vm.forLetter('A')!.path, isNull);
      expect(vm.semuaKata().map((w) => w.word), contains('Apel'));
      vm.dispose();
    });
  });

  test('pesanError menerjemahkan kode error', () {
    expect(pesanError(const AppException('permission-denied')),
        contains('izin admin'));
    expect(pesanError(const AppException('unavailable')), contains('Koneksi'));
    expect(
        pesanError(ModulValidationException('Judul kosong')), 'Judul kosong');
    expect(pesanError(Exception('x')), 'Terjadi kesalahan. Coba lagi.');
  });
}
