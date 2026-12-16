import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/kamus_entry.dart';
import '../models/word.dart';
import '../repositories/kamus_repository.dart';

/// Aset isyarat bawaan (A–Z) digabung dengan aset unggahan admin.
class KamusViewModel extends ChangeNotifier {
  KamusViewModel(this._repo);

  final KamusRepository _repo;

  static const _files = [
    'A.jpeg', 'B.png', 'C.png', 'D.png', 'E.png', 'F.png', 'G.png', //
    'H.png', 'I.png', 'J.mp4', 'K.png', 'L.png', 'M.png', 'N.png',
    'O.png', 'P.png', 'Q.png', 'R.mp4', 'S.png', 'T.png', 'U.png',
    'V.png', 'W.png', 'X.png', 'Y.mp4', 'Z.png',
  ];

  static final List<KamusEntry> _bawaan = [
    for (final f in _files)
      KamusEntry(f.split('.').first, path: 'assets/images/$f'),
  ];

  StreamSubscription<List<KamusEntry>>? _sub;
  List<KamusEntry> _online = const [];
  List<KamusEntry>? _assets;
  bool _disposed = false;

  /// Mulai mendengarkan kamus online. Aman dipanggil berulang kali.
  void start() {
    if (_sub != null) return;
    _sub = _repo.watchOnline().listen(
      (list) {
        _online = list;
        _assets = null;
        notifyListeners();
      },
      onError: (Object e) {
        debugPrint('Gagal memuat kamus: $e');
        _sub?.cancel();
        _sub = null;
      },
    );
  }

  /// Aset bawaan, lalu unggahan admin yang menimpa key yang sama.
  List<KamusEntry> get assets => _assets ??= _gabung();

  List<KamusEntry> _gabung() {
    final hasil = [..._bawaan];
    for (final e in _online) {
      hasil.removeWhere((a) => a.key.toLowerCase() == e.key.toLowerCase());
      hasil.add(e);
    }
    return hasil;
  }

  /// Aset untuk huruf tertentu, atau `null`.
  KamusEntry? forLetter(String letter) {
    for (final a in assets) {
      if (a.key.toUpperCase() == letter.toUpperCase()) return a;
    }
    return null;
  }

  /// Gambar gerakan untuk sebuah kata (bukan huruf), atau `null`.
  Uint8List? imageForWord(String kata) {
    for (final a in assets) {
      if (!a.isLetter && a.key.toLowerCase() == kata.toLowerCase()) {
        return a.bytes;
      }
    }
    return null;
  }

  /// Kata bawaan + kata dari admin, tanpa dobel, terurut.
  List<Word> semuaKata() {
    final bawaan = dictionary.map((w) => w.word.toLowerCase()).toSet();
    return [
      ...dictionary,
      for (final a in assets)
        if (!a.isLetter && !bawaan.contains(a.key.toLowerCase()))
          Word(a.key, 'Kosakata'),
    ]..sort((a, b) => a.word.toLowerCase().compareTo(b.word.toLowerCase()));
  }

  Future<void> simpan(String key, Uint8List bytes, {String? keyLama}) =>
      _repo.simpan(key, bytes, keyLama: keyLama);

  Future<void> hapus(String key) => _repo.hapus(key);

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
