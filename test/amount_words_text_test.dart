// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

void main() {
  group('abbreviate and prefix', () {
    test('AmountFormat.abbreviate', () {
      expect(AmountFormat.abbreviate(1500000), '۱٫۵ میلیون');
      expect(AmountFormat.abbreviate(1500000, persian: false), '1.5M');
      expect(AmountFormat.abbreviate(999), '۹۹۹');
      expect(AmountFormat.abbreviate(1000, persian: false), '1K');
      expect(AmountFormat.abbreviate(2000000000), '۲ میلیارد');
      expect(AmountFormat.abbreviate(3250000000000, persian: false), '3.2T');
      expect(AmountFormat.abbreviate(-1500000, persian: false), '-1.5M');
      expect(
        AmountFormat.abbreviate(1234567, persian: false, fractionDigits: 2),
        '1.23M',
      );
      expect(
        AmountFormat.abbreviateBig(BigInt.parse('5000000000000000'),
            persian: false),
        '5000T',
      );
    });

    testWidgets('AmountWordsText prefix and suffix', (tester) async {
      final c = TextEditingController(text: '21');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AmountWordsText(
              controller: c,
              currency: Currency.usd,
              language: WordsLanguage.en,
              prefix: 'About: ',
              suffix: '!',
            ),
          ),
        ),
      );
      expect(find.text('About: twenty-one dollars!'), findsOneWidget);
    });
  });

  group('AmountWords extras', () {
    test('wordsCurrency reads a Rial field in Toman', () {
      expect(
        AmountWords.fromText('۱٬۲۵۰٬۰۰۰',
            currency: Currency.irr, wordsCurrency: Currency.irt),
        'صد و بیست و پنج هزار تومان',
      );
    });

    test('nullIfZero hides zero, also after conversion', () {
      expect(AmountWords.fromText('0', currency: Currency.irt), isNotNull);
      expect(
        AmountWords.fromText('0', currency: Currency.irt, nullIfZero: true),
        isNull,
      );
      expect(
        AmountWords.fromText('5',
            currency: Currency.irr,
            wordsCurrency: Currency.irt,
            nullIfZero: true),
        isNull,
      );
    });

    test('omitOneBeforeThousand can be turned off', () {
      expect(
          AmountWords.fromText('1000', currency: Currency.irt), 'هزار تومان');
      expect(
        AmountWords.fromText('1000',
            currency: Currency.irt, omitOneBeforeThousand: false),
        'یک هزار تومان',
      );
    });

    test('slash is a decimal separator', () {
      expect(
        AmountWords.fromText('۱۲/۵',
            currency: Currency.usd, language: WordsLanguage.en),
        'twelve dollars and fifty cents',
      );
    });

    test('valuesEqual ignores digits and grouping', () {
      expect(AmountFormat.valuesEqual('۱۲۳٬۰۰۰', '123000'), isTrue);
      expect(AmountFormat.valuesEqual('123,000', '123001'), isFalse);
      expect(AmountFormat.valuesEqual('', 'abc'), isTrue);
    });
  });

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
