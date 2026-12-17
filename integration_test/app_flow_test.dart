// Integration test IsyaratKita (Phase 4).
//
// Yang dijalankan adalah aplikasi yang sebenarnya (IsyaratKitaApp ->
// CloudAuthGate -> MainShell -> layar -> ViewModel -> Repository). Satu-satunya
// yang diganti adalah backend:
//   * Firestore  -> FakeFirebaseFirestore (repository Firestore ASLI tetap dipakai)
//   * Firebase Auth -> _FakeAuth (supaya sandi salah / offline bisa dipaksa)
// Jadi tes ini tidak butuh internet, akun Firebase, maupun data produksi.
//
// Letak file: integration_test/app_flow_test.dart
// Jalankan : flutter test integration_test -d <ID_PERANGKAT>

import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:isyarat_kita/main.dart' show IsyaratKitaApp;
import 'package:isyarat_kita/models/app_exception.dart';
import 'package:isyarat_kita/repositories/admin_modul_repository.dart';
import 'package:isyarat_kita/repositories/admin_repository.dart';
import 'package:isyarat_kita/repositories/auth_repository.dart';
import 'package:isyarat_kita/repositories/kamus_repository.dart';
import 'package:isyarat_kita/repositories/modul_repository.dart';
import 'package:isyarat_kita/repositories/progress_repository.dart';
import 'package:isyarat_kita/repositories/quiz_repository.dart';
import 'package:isyarat_kita/repositories/user_repository.dart';
import 'package:isyarat_kita/user_ui/user_widgets.dart' show UserBottomNav;
import 'package:material_ui/material_ui.dart';

const _uid = 'uid-sari';
const _email = 'sari@mail.com';
const _sandi = 'rahasia123';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Login: input kosong, sandi salah, offline, lalu berhasil',
      (tester) async {
    final env = await _Env.create(tester);
    await tester.pumpWidget(env.app());
    await _tunggu(tester, find.text('Selamat datang!'));

    // 1. Input kosong -> pesan validasi.
    await _tapText(tester, 'Masuk Sekarang');
    await _tunggu(tester, find.textContaining('Email atau kata sandi salah'));

    // 2. Sandi salah -> tetap di layar login.
    await _isiLogin(tester, _email, 'salahsandi1');
    await _tapText(tester, 'Masuk Sekarang');
    await _tunggu(tester, find.textContaining('Email atau kata sandi salah'));
    expect(find.text('Selamat datang, Sari'), findsNothing);

    // 3. Offline -> pesan koneksi, BUKAN "sandi salah".
    env.auth.offline = true;
    await _isiLogin(tester, _email, _sandi);
    await _tapText(tester, 'Masuk Sekarang');
    await _tunggu(tester, find.text('Tidak ada koneksi internet. Coba lagi.'));

    // 4. Online lagi -> masuk ke Beranda dengan nama dari Firestore.
    env.auth.offline = false;
    await _tapText(tester, 'Masuk Sekarang');
    await _tunggu(tester, find.text('Selamat datang, Sari'));
  });

  testWidgets('Empat tab pada aplikasi yang sebenarnya', (tester) async {
    final env = await _Env.create(tester);
    await _masuk(tester, env);

    await _tapFinder(tester, _tab(Icons.menu_book_outlined));
    await _tunggu(tester, find.text('Modul Pembelajaran'));
    // Hanya modul terbit; draft tidak boleh tampil ke user.
    await _tunggu(tester, find.text('Abjad BISINDO'));
    expect(find.text('Sapaan Dasar'), findsOneWidget);
    expect(find.text('Modul Draft'), findsNothing);

    await _tapFinder(tester, _tab(Icons.sign_language_outlined));
    await _tunggu(tester, find.text('Kamus BISINDO'));

    await _tapFinder(tester, _tab(Icons.person_outline_rounded));
    await _tunggu(tester, find.text('Sari Dewi'));
    expect(find.text(_email), findsOneWidget);

    await _tapFinder(tester, _tab(Icons.home_outlined));
    await _tunggu(tester, find.text('Selamat datang, Sari'));
  });

  testWidgets('Alur inti: buka modul, baca materi, kerjakan kuis, nilai tersimpan',
      (tester) async {
    final env = await _Env.create(tester);
    await _masuk(tester, env);

    // Modul -> materi.
    await _tapFinder(tester, _tab(Icons.menu_book_outlined));
    await _tapText(tester, 'Abjad BISINDO');
    await _tunggu(tester, find.text('Pengenalan Huruf'));
    expect(find.text('Isi materi pengenalan huruf.'), findsOneWidget);

    // Materi -> kuis.
    await _tapText(tester, 'Kuis Pembelajaran');
    await _tunggu(tester, find.text('Pertanyaan 1 dari 2'));

    // Tombol belum boleh lanjut sebelum ada jawaban terpilih.
    await _tapText(tester, 'Pilihan A'); // soal 1: jawaban benar
    await _tapText(tester, 'Berikutnya');
    await _tunggu(tester, find.text('Pertanyaan 2 dari 2'));

    await _tapText(tester, 'Opsi W'); // soal 2: jawaban salah (benar = Opsi X)
    await _tapText(tester, 'Selesaikan Kuis');
    await _tunggu(tester, find.text('Kuis Selesai!'));
    expect(find.text('50'), findsOneWidget);

    // Nilai benar-benar tertulis lewat repository ke Firestore.
    final doc = (await tester.runAsync(
      () => env.db
          .collection('users')
          .doc(_uid)
          .collection('progress')
          .doc('modul-01')
          .get(),
    ))!;
    expect(doc.exists, isTrue);
    expect(doc.data()!['lastScore'], 50);
    expect(doc.data()!['totalQuestions'], 2);

    // Kembali ke daftar modul: progres ikut berubah.
    await _tapText(tester, 'Kembali ke Materi');
    await _tunggu(tester, find.text('Pengenalan Huruf'));
    await tester.binding.handlePopRoute();
    await _tunggu(tester, find.text('1 dari 2 modul'));
    expect(find.text('Selesai'), findsOneWidget);

    // Profil menampilkan progres yang sama.
    await _tapFinder(tester, _tab(Icons.person_outline_rounded));
    await _tunggu(tester, find.text('PROGRES BELAJAR'));
    expect(find.text('1 dari 2 modul'), findsOneWidget);
  });

  testWidgets('Edit nama profil tersimpan dan tampil di Profil', (tester) async {
    final env = await _Env.create(tester);
    await _masuk(tester, env);

    await _tapFinder(tester, _tab(Icons.person_outline_rounded));
    await _tapText(tester, 'Edit Profil');
    await _tunggu(tester, find.text('Nama lengkap'));

    await tester.enterText(find.byType(TextField).first, 'Sari Dewi Anggraini');
    await _tapText(tester, 'Simpan Nama');
    await _tunggu(tester, find.text('Nama berhasil diperbarui.'));

    final doc = (await tester.runAsync(
      () => env.db.collection('users').doc(_uid).get(),
    ))!;
    expect(doc.data()!['name'], 'Sari Dewi Anggraini');

    await tester.binding.handlePopRoute();
    await _tunggu(tester, find.text('Sari Dewi Anggraini'));
  });

  testWidgets('Logout kembali ke layar login', (tester) async {
    final env = await _Env.create(tester);
    await _masuk(tester, env);

    await _tapFinder(tester, _tab(Icons.person_outline_rounded));
    await _tapText(tester, 'Keluar');
    await _tunggu(tester, find.text('Keluar dari akun?'));

    // Batal dulu: sesi harus tetap ada.
    await _tapText(tester, 'Batal');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Keluar dari akun?'), findsNothing);
    expect(find.text('Sari Dewi'), findsOneWidget);

    await _tapText(tester, 'Keluar');
    await _tapText(tester, 'Ya, Keluar');
    await _tunggu(tester, find.text('Selamat datang!'));
    expect(find.text('Sari Dewi'), findsNothing);
  });
}

// ───────────────────────── Lingkungan uji ─────────────────────────

class _Env {
  _Env._(this.db, this.auth);

  final FakeFirebaseFirestore db;
  final _FakeAuth auth;

  static Future<_Env> create(WidgetTester tester) async {
    final env = _Env._(FakeFirebaseFirestore(), _FakeAuth());
    await tester.runAsync(env._seed);
    return env;
  }

  Future<void> _seed() async {
    await db.collection('users').doc(_uid).set({
      'name': 'Sari Dewi',
      'email': _email,
      'role': 'user',
    });

    final moduls = db.collection('moduls');
    await moduls.doc('modul-01').set({
      'title': 'Abjad BISINDO',
      'description': 'Belajar huruf dasar.',
      'order': 1,
      'published': true,
    });
    await moduls.doc('modul-02').set({
      'title': 'Sapaan Dasar',
      'description': 'Salam dan sapaan.',
      'order': 2,
      'published': true,
    });
    await moduls.doc('modul-03').set({
      'title': 'Modul Draft',
      'order': 3,
      'published': false,
    });

    await moduls.doc('modul-01').collection('materi').doc('materi-01').set({
      'title': 'Pengenalan Huruf',
      'body': 'Isi materi pengenalan huruf.',
      'order': 1,
    });

    final soal = moduls.doc('modul-01').collection('soal');
    await soal.doc('soal-01').set({
      'text': 'Huruf apa pada isyarat pertama?',
      'options': ['Pilihan A', 'Pilihan B', 'Pilihan C', 'Pilihan D'],
      'correct': 0,
      'order': 1,
    });
    await soal.doc('soal-02').set({
      'text': 'Huruf apa pada isyarat kedua?',
      'options': ['Opsi W', 'Opsi X', 'Opsi Y', 'Opsi Z'],
      'correct': 1,
      'order': 2,
    });
  }

  Widget app() => IsyaratKitaApp(
        auth: auth,
        users: FirestoreUserRepository(db: db),
        moduls: FirestoreModulRepository(db: db),
        quiz: FirestoreQuizRepository(db: db),
        progress: FirestoreProgressRepository(db: db),
        kamus: FirestoreKamusRepository(db: db),
        adminModul: FirestoreAdminModulRepository(db: db),
        admin: FirestoreAdminRepository(db: db),
      );
}

/// Auth palsu: hanya satu akun yang valid, dan bisa dipaksa offline.
class _FakeAuth implements AuthRepository {
  final _controller = StreamController<String?>.broadcast();
  String? _currentUid;
  bool offline = false;

  @override
  String? get currentUid => _currentUid;

  @override
  String? get currentEmail => _currentUid == null ? null : _email;

  @override
  Stream<String?> authStateChanges() async* {
    yield _currentUid;
    yield* _controller.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (offline) throw const AppException('network-request-failed');
    if (email != _email || password != _sandi) {
      throw const AppException('invalid-credential');
    }
    _currentUid = _uid;
    _controller.add(_uid);
  }

  @override
  Future<void> signOut() async {
    _currentUid = null;
    _controller.add(null);
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<String> createAccount(
          {required String email, required String password}) async =>
      'uid-baru';

  @override
  Future<void> deleteCurrentAccount() async {}
}

// ───────────────────────── Pembantu ─────────────────────────

/// Menjalankan aplikasi lalu login sebagai user uji sampai Beranda tampil.
Future<void> _masuk(WidgetTester tester, _Env env) async {
  await tester.pumpWidget(env.app());
  await _tunggu(tester, find.text('Selamat datang!'));
  await _isiLogin(tester, _email, _sandi);
  await _tapText(tester, 'Masuk Sekarang');
  await _tunggu(tester, find.text('Selamat datang, Sari'));
}

Future<void> _isiLogin(WidgetTester tester, String email, String sandi) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), sandi);
  await tester.pump();
}

/// Ikon pada bottom navigation saja. Layar lain (mis. kartu modul di Beranda)
/// juga memakai ikon yang sama, jadi find.byIcon polos bisa salah sasaran.
Finder _tab(IconData icon) => find.descendant(
      of: find.byType(UserBottomNav),
      matching: find.byIcon(icon),
    );

/// Pump berkala sampai [finder] muncul (maks. ~10 detik), gagal bila tidak.
Future<void> _tunggu(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    if (finder.evaluate().isNotEmpty) {
      // Beri waktu animasi masuk (UserReveal, transisi rute) selesai.
      await tester.pump(const Duration(milliseconds: 600));
      return;
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
  fail('Tidak ditemukan dalam 10 detik: ${finder.describeMatch(Plurality.many)}');
}

Future<void> _tapText(WidgetTester tester, String teks) =>
    _tapFinder(tester, find.text(teks));

Future<void> _tapFinder(WidgetTester tester, Finder finder) async {
  await _tunggu(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 100));
}