import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/screens/register.dart';
import 'package:isyarat_kita/user_ui/user_widgets.dart';

/// Hanya menguji validasi, yang berhenti sebelum memanggil Firebase.
Future<void> _daftar(
  WidgetTester tester, {
  String nama = 'Uji',
  String email = 'uji@contoh.com',
  String sandi = 'abc123',
  String konfirmasi = 'abc123',
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(500, 1600);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

  final kolom = find.byType(TextField);
  await tester.enterText(kolom.at(0), nama);
  await tester.enterText(kolom.at(1), email);
  await tester.enterText(kolom.at(2), sandi);
  await tester.enterText(kolom.at(3), konfirmasi);

  final tombol = find.widgetWithText(UserPrimaryButton, 'Daftar');
  await tester.ensureVisible(tombol);
  await tester.tap(tombol);
  await tester.pump();
}

void main() {
  testWidgets('menolak kolom kosong', (tester) async {
    await _daftar(tester, nama: '');
    expect(find.text('Isi semua kolom.'), findsOneWidget);
  });

  testWidgets('menolak format email salah', (tester) async {
    await _daftar(tester, email: 'bukan-email');
    expect(find.text('Format email tidak valid.'), findsOneWidget);
  });

  testWidgets('menolak sandi tanpa angka', (tester) async {
    await _daftar(tester, sandi: 'abcdef', konfirmasi: 'abcdef');
    expect(
      find.text('Kata sandi minimal 6 karakter, berisi huruf dan angka.'),
      findsOneWidget,
    );
  });

  testWidgets('menolak konfirmasi sandi berbeda', (tester) async {
    await _daftar(tester, konfirmasi: 'abc124');
    expect(find.text('Konfirmasi kata sandi tidak sama.'), findsOneWidget);
  });
}
