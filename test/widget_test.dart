import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/user_ui/user_widgets.dart';

void main() {
  testWidgets('UserBottomNav memanggil onTap dengan indeks tab yang benar',
      (WidgetTester tester) async {
    int? tapped;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar:
              UserBottomNav(index: 0, onTap: (i) => tapped = i),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.sign_language_outlined));
    expect(tapped, 2);

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    expect(tapped, 3);
  });
}