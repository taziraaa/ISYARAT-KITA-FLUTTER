import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/widgets.dart';

void main() {
  testWidgets('AppBottomNav memanggil onTap dengan indeks tab yang benar',
      (WidgetTester tester) async {
    int? tapped;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar:
              AppBottomNav(index: 0, onTap: (i) => tapped = i),
        ),
      ),
    );

    await tester.tap(find.text('Kamus'));
    expect(tapped, 2);

    await tester.tap(find.text('Profile'));
    expect(tapped, 3);
  });
}