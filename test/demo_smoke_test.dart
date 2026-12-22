// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/main.dart';

void main() {
  testWidgets('the live demo builds and reacts in both languages',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const DemoApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('فارسی'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Smart input: an example, then text of our own.
    await tester.tap(find.text('€1.234,56'));
    await tester.pumpAndSettle();
    expect(find.text('1,234.56'), findsOneWidget);
    await tester.tap(find.text('فارسی'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('25,000,000 ریال'));
    await tester.pumpAndSettle();
    expect(
      find.text('۲۵,۰۰۰,۰۰۰ ریال = ۲,۵۰۰,۰۰۰ تومان'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'دو میلیون و پانصد',
    );
    await tester.pumpAndSettle();
    expect(find.text('کدام مبلغ منظورتان است؟'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Wide screen: the cards sit side by side in a grid.
    tester.view.physicalSize = const Size(3900, 3000);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
