import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/viewmodels/load_status.dart';
import 'package:isyarat_kita/viewmodels/quiz_view_model.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeProgressRepository progress;

  QuizViewModel build(FakeQuizRepository quiz,
          {Duration timeout = const Duration(milliseconds: 50)}) =>
      QuizViewModel(
        modulId: 'm1',
        uid: 'u1',
        quiz: quiz,
        progress: progress,
        saveTimeout: timeout,
      );

  setUp(() => progress = FakeProgressRepository());

  test('load: data, empty, dan error', () async {
    final ok = build(FakeQuizRepository([soalContoh()]));
    expect(ok.status, LoadStatus.loading);
    await ok.load();
    expect(ok.status, LoadStatus.data);

    final kosong = build(FakeQuizRepository([]));
    await kosong.load();
    expect(kosong.status, LoadStatus.empty);

    final gagal = build(FakeQuizRepository([])..fail = true);
    await gagal.load();
    expect(gagal.status, LoadStatus.error);
  });

  test('menyelesaikan kuis menghitung nilai dan menyimpan progres', () async {
    final vm = build(FakeQuizRepository([
      soalContoh(text: 'Satu', correct: 0),
      soalContoh(text: 'Dua', correct: 1),
    ]));
    await vm.load();

    expect(vm.bisaLanjut, isFalse);
    vm.pilih(0);
    await vm.berikutnya();
    expect(vm.nomor, 1);
    expect(vm.terakhir, isTrue);

    vm.pilih(3); // salah
    final hasil = await vm.berikutnya();

    expect(hasil, SaveResult.saved);
    expect(vm.selesai, isTrue);
    expect(vm.jumlahBenar, 1);
    expect(vm.nilaiAkhir, 50);
    expect(progress.saved.single,
        (uid: 'u1', modulId: 'm1', nilai: 50, jumlah: 2));
  });

  test('simpan yang tidak dikonfirmasi server dianggap tertunda', () async {
    progress.pending = Completer<void>().future;
    final vm = build(FakeQuizRepository([soalContoh()]));
    await vm.load();
    vm.pilih(0);

    expect(await vm.berikutnya(), SaveResult.pending);
    expect(vm.selesai, isTrue);
    expect(vm.menyimpan, isFalse);
  });

  test('gagal menyimpan tidak menyelesaikan kuis', () async {
    progress.failWith = Exception('x');
    final vm = build(FakeQuizRepository([soalContoh()]));
    await vm.load();
    vm.pilih(0);

    expect(await vm.berikutnya(), SaveResult.failed);
    expect(vm.selesai, isFalse);
  });

  test('ulangi mengosongkan jawaban', () async {
    final vm = build(FakeQuizRepository([soalContoh()]));
    await vm.load();
    vm.pilih(0);
    await vm.berikutnya();
    vm.ulangi();
    expect(vm.selesai, isFalse);
    expect(vm.nomor, 0);
    expect(vm.jawabanSaatIni, -1);
  });
}
