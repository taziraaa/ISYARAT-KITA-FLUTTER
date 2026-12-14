import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:isyarat_kita/widgets.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Navigasi empat tab pada perangkat', (tester) async {
    await tester.pumpWidget(MaterialApp(home: _NavigationHarness()));
    for (final entry in ['Modul', 'Kamus', 'Profile', 'Beranda']) {
      await tester.tap(find.text(entry));
      await tester.pumpAndSettle();
      expect(find.text('Halaman $entry'), findsOneWidget);
    }
  });
}

class _NavigationHarness extends StatefulWidget {
  @override
  State<_NavigationHarness> createState() => _NavigationHarnessState();
}
class _NavigationHarnessState extends State<_NavigationHarness> {
  int index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Text('Halaman ${['Beranda', 'Modul', 'Kamus', 'Profile'][index]}')),
    bottomNavigationBar: AppBottomNav(index: index, onTap: (i) => setState(() => index = i)),
  );
}
