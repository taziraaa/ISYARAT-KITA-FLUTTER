import 'dart:async';

import 'package:flutter/foundation.dart';

/// Dasar ViewModel yang berlangganan stream dan aman dipanggil
/// `notifyListeners` setelah di-dispose.
abstract class SafeNotifier extends ChangeNotifier {
  bool _disposed = false;
  final List<StreamSubscription<dynamic>> _subs = [];

  @protected
  void listenTo<T>(
    Stream<T> stream,
    void Function(T value) onData,
    void Function(Object error) onError,
  ) {
    _subs.add(stream.listen(onData, onError: onError));
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
