// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

void main() {
  group('AmountWords.fromText', () {
    test('reads Persian digits and separators', () {
      expect(
        AmountWords.fromText('۱۲۳٬۰۰۰', currency: Currency.irt),
        'صد و بیست و سه هزار تومان',
      );
    });

    test('reads Latin digits with decimals', () {
      expect(
        AmountWords.fromText(
          '1,250.5',
          currency: Currency.usd,
          language: WordsLanguage.en,
        ),
        'one thousand two hundred fifty dollars and fifty cents',
      );
    });

    test('returns null when there are no digits', () {
      expect(AmountWords.fromText('', currency: Currency.usd), isNull);
      expect(AmountWords.fromText('abc', currency: Currency.usd), isNull);
    });
  });

  group('AmountWordsText', () {
    testWidgets('follows the controller', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AmountWordsText(
              controller: controller,
              currency: Currency.usd,
              language: WordsLanguage.en,
            ),
          ),
        ),
      );
      expect(find.byType(Text), findsNothing);

      controller.text = '21';
      await tester.pump();
      expect(find.text('twenty-one dollars'), findsOneWidget);

      controller.text = '';
      await tester.pump();
      expect(find.byType(Text), findsNothing);
    });
  });
}
