// Letak file: test/viewmodels/admin_view_model_test.dart
//
// Menutup celah Langkah 2.4: sisi admin (ViewModel daftar modul dan validasi
// soal) belum punya tes, dan perbaikan D-01 (email cadangan dari Auth) belum
// dijaga tes.

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/admin/validators.dart';
import 'package:isyarat_kita/models/app_user.dart';
import 'package:isyarat_kita/models/modul.dart';
import 'package:isyarat_kita/models/modul_draft.dart';
import 'package:isyarat_kita/repositories/admin_modul_repository.dart';
import 'package:isyarat_kita/repositories/admin_repository.dart';
import 'package:isyarat_kita/repositories/modul_repository.dart';
import 'package:isyarat_kita/viewmodels/admin/admin_modul_view_model.dart';
import 'package:isyarat_kita/viewmodels/auth_view_model.dart';
import 'package:isyarat_kita/viewmodels/load_status.dart';

import '../helpers/fakes.dart';

class _AuthDenganEmail extends FakeAuthRepository {
  @override
  String? get currentEmail => 'admin@mail.com';
}

SoalDraft _soal({
  String text = 'Huruf apa ini?',
  List<String> pilihan = const ['A', 'B', 'C', 'D'],
}) =>
    SoalDraft(text, [for (final p in pilihan) OptionDraft(p)]);

void main() {
  group('validasiSoal', () {
    test('soal lengkap dianggap valid', () {
      expect(validasiSoal(_soal()), isNull);
    });

    test('pertanyaan kosong ditolak', () {
      expect(validasiSoal(_soal(text: '   ')), 'Pertanyaan belum diisi.');
    });

    test('pertanyaan lebih dari 1000 karakter ditolak', () {
      expect(validasiSoal(_soal(text: 'x' * 1001)), contains('terlalu panjang'));
    });

    test('pilihan kosong ditolak dan menyebut hurufnya', () {
      final pesan = validasiSoal(_soal(pilihan: ['A', 'B', '', 'D']));
      expect(pesan, contains('C'));
      expect(pesan, contains('belum diisi'));
    });

    test('pilihan lebih dari 500 karakter ditolak', () {
      final pesan = validasiSoal(_soal(pilihan: ['A', 'B', 'C', 'y' * 501]));
      expect(pesan, contains('D'));
      expect(pesan, contains('terlalu panjang'));
    });
  });

  group('AdminModulViewModel', () {
    late FakeFirebaseFirestore db;

    AdminModulViewModel buat(ModulRepository moduls) {
      final vm = AdminModulViewModel(
        moduls: moduls,
        admin: FirestoreAdminModulRepository(db: db),
        tools: FirestoreAdminRepository(db: db),
      );
      addTearDown(vm.dispose);
      return vm;
    }

    setUp(() => db = FakeFirebaseFirestore());

    test('tambah, ubah, terbitkan, lalu hapus modul', () async {
      final repo = FirestoreModulRepository(db: db);
      final vm = buat(repo)..start();
      await pumpEventQueue();
      expect(vm.status, LoadStatus.empty);

      // Modul baru selalu berstatus draft.
      await vm.tambah(title: 'Modul Baru', description: 'Deskripsi');
      await pumpEventQueue();
      expect(vm.status, LoadStatus.data);
      expect(vm.moduls.single.title, 'Modul Baru');
      expect(vm.moduls.single.published, isFalse);
      final id = vm.moduls.single.id;

      // Draft tidak boleh terlihat oleh user.
      expect(await repo.watchPublishedModuls().first, isEmpty);

      await vm.ubah(id: id, title: 'Judul Baru', description: 'Baru');
      await vm.setPublished(id, true);
      await pumpEventQueue();
      expect(vm.moduls.single.title, 'Judul Baru');
      expect(vm.moduls.single.published, isTrue);
      expect((await repo.watchPublishedModuls().first).map((m) => m.id), [id]);

      await vm.hapus(id);
      await pumpEventQueue();
      expect(vm.status, LoadStatus.empty);
    });

    test('error memuat berstatus error, retry memulihkan', () async {
      final moduls = FakeModulRepository();
      final vm = buat(moduls)..start();

      moduls.all.addError(Exception('gagal'));
      await pumpEventQueue();
      expect(vm.status, LoadStatus.error);
      expect(vm.hasError, isTrue);

      vm.retry();
      moduls.all.add(const [Modul(id: 'a', title: 'A')]);
      await pumpEventQueue();
      expect(vm.status, LoadStatus.data);
      expect(vm.hasError, isFalse);
    });
  });

  group('AuthViewModel.email (D-01)', () {
    test('memakai email Auth bila profil tidak punya email', () async {
      final auth = _AuthDenganEmail();
      final users = FakeUserRepository();
      final vm = AuthViewModel(auth: auth, users: users);
      addTearDown(vm.dispose);

      auth.controller.add('u1');
      await pumpEventQueue();
      users.controller.add(
        const AppUser(uid: 'u1', name: 'Admin', email: '', role: 'admin'),
      );
      await pumpEventQueue();
      expect(vm.email, 'admin@mail.com');

      // Bila profil punya email, email profil yang dipakai.
      users.controller.add(const AppUser(
          uid: 'u1', name: 'Admin', email: 'profil@mail.com', role: 'admin'));
      await pumpEventQueue();
      expect(vm.email, 'profil@mail.com');
    });
  });
}