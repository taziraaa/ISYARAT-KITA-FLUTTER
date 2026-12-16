import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/models/app_exception.dart';
import 'package:isyarat_kita/repositories/firebase_guard.dart';

void main() {
  test('guardFuture mengubah FirebaseException menjadi AppException', () async {
    await expectLater(
      guardFuture<void>(() async =>
          throw FirebaseException(plugin: 'x', code: 'permission-denied')),
      throwsA(isA<AppException>()
          .having((e) => e.code, 'code', 'permission-denied')),
    );
  });

  test('guarded() menerjemahkan error pada stream', () async {
    final stream = Stream<int>.error(
      FirebaseException(plugin: 'x', code: 'unavailable'),
    ).guarded();
    await expectLater(
      stream,
      emitsError(isA<AppException>().having((e) => e.code, 'code', 'unavailable')),
    );
  });
}
