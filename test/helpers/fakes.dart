import 'dart:async';
import 'dart:typed_data';

import 'package:isyarat_kita/models/app_user.dart';
import 'package:isyarat_kita/models/kamus_entry.dart';
import 'package:isyarat_kita/models/materi.dart';
import 'package:isyarat_kita/models/modul.dart';
import 'package:isyarat_kita/models/progress_entry.dart';
import 'package:isyarat_kita/models/soal.dart';
import 'package:isyarat_kita/repositories/auth_repository.dart';
import 'package:isyarat_kita/repositories/kamus_repository.dart';
import 'package:isyarat_kita/repositories/modul_repository.dart';
import 'package:isyarat_kita/repositories/progress_repository.dart';
import 'package:isyarat_kita/repositories/quiz_repository.dart';
import 'package:isyarat_kita/repositories/user_repository.dart';

/// Repository palsu berbasis StreamController supaya tes ViewModel bisa
/// mengatur kapan data atau error datang.
class FakeModulRepository implements ModulRepository {
  final all = StreamController<List<Modul>>.broadcast();
  final one = StreamController<Modul?>.broadcast();
  final materi = StreamController<DaftarMateri>.broadcast();

  @override
  Stream<List<Modul>> watchAllModuls() => all.stream;

  @override
  Stream<List<Modul>> watchPublishedModuls() =>
      all.stream.map((l) => l.where((m) => m.published).toList());

  @override
  Stream<Modul?> watchModul(String id) => one.stream;

  @override
  Stream<DaftarMateri> watchMateri(String modulId) => materi.stream;
}

class FakeProgressRepository implements ProgressRepository {
  final controller = StreamController<List<ProgressEntry>>.broadcast();
  final saved = <({String uid, String modulId, int nilai, int jumlah})>[];

  /// Bila diisi, simpanNilai menunggu future ini (meniru offline).
  Future<void>? pending;
  Object? failWith;

  @override
  Stream<List<ProgressEntry>> watchProgress(String uid) => controller.stream;

  @override
  Future<void> simpanNilai({
    required String uid,
    required String modulId,
    required int nilai,
    required int jumlahSoal,
  }) async {
    if (failWith != null) throw failWith!;
    saved.add((uid: uid, modulId: modulId, nilai: nilai, jumlah: jumlahSoal));
    await pending;
  }
}

class FakeQuizRepository implements QuizRepository {
  FakeQuizRepository(this.soal);

  List<Soal> soal;
  bool fail = false;

  @override
  Future<List<Soal>> ambilSoal(String modulId) async {
    if (fail) throw Exception('gagal');
    return soal;
  }
}

class FakeUserRepository implements UserRepository {
  final controller = StreamController<AppUser?>.broadcast();
  final names = <String>[];

  @override
  Stream<AppUser?> watchUser(String uid) => controller.stream;

  @override
  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
  }) async {}

  @override
  Future<void> updateName(String uid, String name) async => names.add(name);
}

class FakeKamusRepository implements KamusRepository {
  final controller = StreamController<List<KamusEntry>>.broadcast();

  @override
  Stream<List<KamusEntry>> watchOnline() => controller.stream;

  @override
  Future<void> simpan(String key, Uint8List bytes, {String? keyLama}) async {}

  @override
  Future<void> hapus(String key) async {}
}

Soal soalContoh({String text = 'Huruf apa ini?', int correct = 0}) => Soal(
      text: text,
      options: const [
        'Jawaban satu',
        'Jawaban dua',
        'Jawaban tiga',
        'Jawaban empat'
      ],
      correct: correct,
    );

class FakeAuthRepository implements AuthRepository {
  final controller = StreamController<String?>.broadcast();
  bool deleted = false;
  Object? profileFails;

  @override
  String? get currentUid => null;
  @override
  String? get currentEmail => null;
  @override
  Stream<String?> authStateChanges() => controller.stream;

  @override
  Future<void> signIn(
      {required String email, required String password}) async {}

  @override
  Future<void> signOut() async => controller.add(null);

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<String> createAccount(
          {required String email, required String password}) async =>
      'baru';

  @override
  Future<void> deleteCurrentAccount() async => deleted = true;
}
