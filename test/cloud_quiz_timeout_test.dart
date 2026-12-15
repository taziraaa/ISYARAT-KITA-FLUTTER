import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/screens/cloud_quiz.dart';
import 'package:isyarat_kita/services/progress_service.dart';
import 'package:isyarat_kita/services/quiz_service.dart';

class _SoalPalsu implements QuizService {
  @override
  Future<List<OnlineQuestion>> ambilSoal(String modulId) async => [
        OnlineQuestion(
          text: 'Huruf apa ini?',
          options: ['Jawaban satu', 'Jawaban dua', 'Jawaban tiga', 'Jawaban empat'],
          correct: 0,
        ),
      ];
}

/// Meniru kondisi offline: penyimpanan tidak pernah dikonfirmasi server.
class _SimpanTertunda implements ProgressService {
  @override
  Future<void> simpanNilai({
    required String modulId,
    required int nilai,
    required int jumlahSoal,
  }) =>
      Completer<void>().future;
}

void main() {
  testWidgets('pesan koneksi muncul saat simpan nilai timeout', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(500, 1600);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: CloudQuizScreen(
        modulId: 'm',
        modulTitle: 'Modul Uji',
        quizService: _SoalPalsu(),
        progressService: _SimpanTertunda(),
      ),
    ));
    await tester.pump();

    await tester.tap(find.text('Jawaban satu'));
    await tester.pump();
    await tester.tap(find.text('Selesaikan Kuis'));
    await tester.pump();

    await tester.pump(const Duration(seconds: 4));
    await tester.pump();

    expect(find.textContaining('Koneksi internet bermasalah'), findsOneWidget);
  });
}