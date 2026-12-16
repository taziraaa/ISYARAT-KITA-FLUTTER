import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/soal.dart';
import '../repositories/progress_repository.dart';
import '../repositories/quiz_repository.dart';
import 'load_status.dart';

/// Hasil percobaan menyimpan nilai.
enum SaveResult { saved, pending, failed, ignored }

class QuizViewModel extends ChangeNotifier {
  QuizViewModel({
    required this.modulId,
    required String uid,
    required QuizRepository quiz,
    required ProgressRepository progress,
    this.saveTimeout = const Duration(seconds: 3),
  })  : _uid = uid,
        _quiz = quiz,
        _progress = progress;

  final String modulId;
  final String _uid;
  final QuizRepository _quiz;
  final ProgressRepository _progress;

  /// Batas tunggu konfirmasi server; lewat dari ini nilai dianggap tertunda
  /// (tersimpan lokal, akan terkirim saat online).
  final Duration saveTimeout;

  bool _disposed = false;
  LoadStatus _status = LoadStatus.loading;
  List<Soal> _soal = const [];
  List<int> _jawaban = [];
  int _nomor = 0;
  bool _menyimpan = false;
  bool _selesai = false;
  int _nilaiAkhir = 0;
  int _jumlahBenar = 0;

  LoadStatus get status => _status;
  List<Soal> get soal => _soal;
  int get nomor => _nomor;
  bool get menyimpan => _menyimpan;
  bool get selesai => _selesai;
  int get nilaiAkhir => _nilaiAkhir;
  int get jumlahBenar => _jumlahBenar;
  bool get terakhir => _nomor == _soal.length - 1;
  Soal get soalSaatIni => _soal[_nomor];
  int get jawabanSaatIni => _jawaban[_nomor];
  bool get bisaLanjut => !_menyimpan && _jawaban[_nomor] >= 0;

  Future<void> load() async {
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      _soal = await _quiz.ambilSoal(modulId);
      _jawaban = List.filled(_soal.length, -1);
      _status = _soal.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } catch (_) {
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  void pilih(int index) {
    if (_menyimpan || _status != LoadStatus.data) return;
    _jawaban[_nomor] = index;
    notifyListeners();
  }

  void sebelumnya() {
    if (_menyimpan || _nomor == 0) return;
    _nomor--;
    notifyListeners();
  }

  /// Pindah ke soal berikutnya, atau menghitung dan menyimpan nilai bila
  /// sudah di soal terakhir.
  Future<SaveResult> berikutnya() async {
    if (!bisaLanjut) return SaveResult.ignored;

    if (!terakhir) {
      _nomor++;
      notifyListeners();
      return SaveResult.ignored;
    }

    var benar = 0;
    for (var i = 0; i < _soal.length; i++) {
      if (_jawaban[i] == _soal[i].correct) benar++;
    }
    final nilai = (benar / _soal.length * 100).round();

    _menyimpan = true;
    notifyListeners();

    try {
      var tertunda = false;
      await _progress
          .simpanNilai(
            uid: _uid,
            modulId: modulId,
            nilai: nilai,
            jumlahSoal: _soal.length,
          )
          .timeout(saveTimeout, onTimeout: () => tertunda = true);

      _jumlahBenar = benar;
      _nilaiAkhir = nilai;
      _selesai = true;
      return tertunda ? SaveResult.pending : SaveResult.saved;
    } catch (_) {
      return SaveResult.failed;
    } finally {
      _menyimpan = false;
      notifyListeners();
    }
  }

  void ulangi() {
    _jawaban = List.filled(_soal.length, -1);
    _nomor = 0;
    _selesai = false;
    _nilaiAkhir = 0;
    _jumlahBenar = 0;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
