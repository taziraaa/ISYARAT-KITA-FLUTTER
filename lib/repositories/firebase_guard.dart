import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../models/app_exception.dart';

/// Mengubah error Firebase menjadi [AppException] agar lapisan di atas
/// repository tidak perlu mengenal tipe Firebase.
AppException toAppException(Object error) {
  if (error is AppException) return error;
  if (error is FirebaseException) return AppException(error.code, error.message);
  return AppException('unknown', error.toString());
}

/// Menjalankan [body] dan menerjemahkan [FirebaseException] menjadi
/// [AppException]. Error lain dilempar apa adanya.
Future<T> guardFuture<T>(Future<T> Function() body) async {
  try {
    return await body();
  } on FirebaseException catch (e) {
    throw AppException(e.code, e.message);
  }
}

extension GuardedStream<T> on Stream<T> {
  /// Menerjemahkan error Firebase pada stream menjadi [AppException].
  Stream<T> guarded() => transform(
        StreamTransformer<T, T>.fromHandlers(
          handleError: (error, stackTrace, sink) =>
              sink.addError(toAppException(error), stackTrace),
        ),
      );
}
