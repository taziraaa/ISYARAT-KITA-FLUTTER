import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:isyarat_kita/user_ui/user_widgets.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Navigasi empat tab pada perangkat', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: _NavigationHarness()));

    // Tab aktif memakai ikon terisi, tab lain memakai ikon outline.
    final langkah = {
      Icons.menu_book_outlined: 'Halaman Modul',
      Icons.sign_language_outlined: 'Halaman Kamus',
      Icons.person_outline_rounded: 'Halaman Profile',
      Icons.home_outlined: 'Halaman Beranda',
    };

    for (final e in langkah.entries) {
      await tester.tap(find.byIcon(e.key));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(e.value), findsOneWidget);
    }
  });
}

class _NavigationHarness extends StatefulWidget {
  const _NavigationHarness();

  @override
  State<_NavigationHarness> createState() => _NavigationHarnessState();
}

class _NavigationHarnessState extends State<_NavigationHarness> {
  int index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Text(
              'Halaman ${['Beranda', 'Modul', 'Kamus', 'Profile'][index]}'),
        ),
        bottomNavigationBar:
            UserBottomNav(index: index, onTap: (i) => setState(() => index = i)),
      );
}