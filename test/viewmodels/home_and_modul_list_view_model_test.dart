import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/models/app_user.dart';
import 'package:isyarat_kita/models/modul.dart';
import 'package:isyarat_kita/models/progress_entry.dart';
import 'package:isyarat_kita/viewmodels/home_view_model.dart';
import 'package:isyarat_kita/viewmodels/load_status.dart';
import 'package:isyarat_kita/viewmodels/modul_list_view_model.dart';

import '../helpers/fakes.dart';

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeUserRepository users;
  late FakeModulRepository moduls;
  late FakeProgressRepository progress;

  setUp(() {
    users = FakeUserRepository();
    moduls = FakeModulRepository();
    progress = FakeProgressRepository();
  });

  group('HomeViewModel', () {
    test('menggabungkan nama depan, modul terbit, dan progres', () async {
      final vm = HomeViewModel(
          uid: 'u1', users: users, moduls: moduls, progress: progress);
      expect(vm.modulStatus, LoadStatus.loading);

      users.controller.add(const AppUser(
          uid: 'u1', name: 'Sari Dewi', email: 'a@b.c', role: 'user'));
      moduls.all.add([
        const Modul(id: 'custom', title: 'Kustom', order: 1),
        const Modul(id: 'modul-01', title: 'Bawaan', order: 5),
        const Modul(id: 'draft', title: 'Draft', published: false),
      ]);
      progress.controller
          .add(const [ProgressEntry(modulId: 'modul-01', lastScore: 80)]);
      await settle();

      expect(vm.userLoaded, isTrue);
      expect(vm.firstName, 'Sari');
      expect(vm.moduls.map((m) => m.id), ['modul-01', 'custom']);
      expect(vm.completedIds, {'modul-01'});
      expect(vm.progressLoaded, isTrue);
      vm.dispose();
    });

    test('error stream ditandai tanpa melempar', () async {
      final vm = HomeViewModel(
          uid: 'u1', users: users, moduls: moduls, progress: progress);
      moduls.all.addError(Exception('x'));
      users.controller.addError(Exception('y'));
      await settle();
      expect(vm.modulStatus, LoadStatus.error);
      expect(vm.userError, isTrue);
      vm.dispose();
    });

    test('daftar kosong berstatus empty', () async {
      final vm = HomeViewModel(
          uid: 'u1', users: users, moduls: moduls, progress: progress);
      moduls.all.add(const []);
      await settle();
      expect(vm.modulStatus, LoadStatus.empty);
      vm.dispose();
    });
  });

  group('ModulListViewModel', () {
    test('menghitung modul selesai dan nilai kuis terakhir', () async {
      final vm =
          ModulListViewModel(uid: 'u1', moduls: moduls, progress: progress);
      moduls.all.add(const [
        Modul(id: 'a', title: 'A', order: 1),
        Modul(id: 'b', title: 'B', order: 2),
        Modul(id: 'c', title: 'C', order: 3),
      ]);
      progress.controller.add([
        ProgressEntry(
            modulId: 'a', lastScore: 60, lastAttemptAt: DateTime(2026, 1, 1)),
        ProgressEntry(
            modulId: 'b', lastScore: 90, lastAttemptAt: DateTime(2026, 2, 1)),
        // modul yang tidak terbit tidak ikut dihitung
        ProgressEntry(
            modulId: 'x', lastScore: 10, lastAttemptAt: DateTime(2026, 3, 1)),
      ]);
      await settle();

      expect(vm.status, LoadStatus.data);
      expect(vm.completedCount, 2);
      expect(vm.isCompleted('c'), isFalse);
      expect(vm.latestScore, 90);
      vm.dispose();
    });

    test('tanpa progres, latestScore null', () async {
      final vm =
          ModulListViewModel(uid: 'u1', moduls: moduls, progress: progress);
      moduls.all.add(const [Modul(id: 'a', title: 'A')]);
      progress.controller.add(const []);
      await settle();
      expect(vm.latestScore, isNull);
      expect(vm.completedCount, 0);
      vm.dispose();
    });
  });
}
