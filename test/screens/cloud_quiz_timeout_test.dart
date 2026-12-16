import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/repositories/progress_repository.dart';
import 'package:isyarat_kita/repositories/quiz_repository.dart';
import 'package:isyarat_kita/screens/cloud_quiz.dart';
import 'package:isyarat_kita/viewmodels/auth_view_model.dart';
import 'package:provider/provider.dart';

import '../helpers/fakes.dart';

Future<void> _bukaKuis(
  WidgetTester tester, {
  required QuizRepository quiz,
  required ProgressRepository progress,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(500, 1600);
  addTearDown(tester.view.reset);

  final auth = FakeAuthRepository();
  await tester.pumpWidget(MultiProvider(
    providers: [
      Provider<QuizRepository>.value(value: quiz),
      Provider<ProgressRepository>.value(value: progress),
      ChangeNotifierProvider<AuthViewModel>(
        create: (_) => AuthViewModel(auth: auth, users: FakeUserRepository()),
      ),
    ],
    child: const MaterialApp(
      home: CloudQuizScreen(modulId: 'm', modulTitle: 'Modul Uji'),
    ),
  ));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('pesan koneksi muncul saat simpan nilai timeout', (tester) async {
    final progress = FakeProgressRepository()
      ..pending = Completer<void>().future;
    await _bukaKuis(
      tester,
      quiz: FakeQuizRepository([soalContoh()]),
      progress: progress,
    );

    await tester.tap(find.text('Jawaban satu'));
    await tester.pump();
    await tester.tap(find.text('Selesaikan Kuis'));
    await tester.pump();

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();

    expect(find.textContaining('Koneksi internet bermasalah'), findsOneWidget);
  });

  testWidgets('kuis selesai menyimpan nilai dan menampilkan hasil',
      (tester) async {
    final progress = FakeProgressRepository();
    await _bukaKuis(
      tester,
      quiz: FakeQuizRepository([soalContoh()]),
      progress: progress,
    );

    await tester.tap(find.text('Jawaban satu'));
    await tester.pump();
    await tester.tap(find.text('Selesaikan Kuis'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(progress.saved.single.nilai, 100);
    expect(find.textContaining('Koneksi internet bermasalah'), findsNothing);
  });

  testWidgets('soal kosong menampilkan pesan', (tester) async {
    await _bukaKuis(
      tester,
      quiz: FakeQuizRepository([]),
      progress: FakeProgressRepository(),
    );
    expect(find.textContaining('Soal belum tersedia'), findsOneWidget);
  });

  testWidgets('gagal memuat soal menampilkan pesan', (tester) async {
    await _bukaKuis(
      tester,
      quiz: FakeQuizRepository([])..fail = true,
      progress: FakeProgressRepository(),
    );
    expect(find.textContaining('Gagal memuat soal'), findsOneWidget);
  });
}
