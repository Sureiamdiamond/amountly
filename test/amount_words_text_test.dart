// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

void main() {
  group('cheque style, MoneyText, scale chip', () {
    test('chequeStyle closes the words', () {
      expect(
        AmountWords.fromText('۱۰۰۰۰۰',
            currency: Currency.irt, chequeStyle: true),
        'فقط صد هزار تومان',
      );
      expect(
        const Money(1200, Currency.usd)
            .toWords(language: WordsLanguage.en, chequeStyle: true),
        'twelve dollars only',
      );
    });

    testWidgets('MoneyText shows number and cheque words', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MoneyText(
              Money(1500000, Currency.irt),
              showWords: true,
              chequeStyle: true,
              language: WordsLanguage.fa,
            ),
          ),
        ),
      );
      expect(find.text('۱,۵۰۰,۰۰۰ تومان'), findsOneWidget);
      expect(find.text('فقط یک میلیون و پانصد هزار تومان'), findsOneWidget);
    });

    testWidgets('MoneyText abbreviate', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MoneyText(
              Money(150000000, Currency.usd),
              language: WordsLanguage.en,
              abbreviate: true,
            ),
          ),
        ),
      );
      expect(find.text('1.5M USD'), findsOneWidget);
    });

    testWidgets('MoneyWordsField showScale and chequeStyle', (tester) async {
      final c = MoneyFieldController(currency: Currency.usd);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyWordsField(
              controller: c,
              language: WordsLanguage.en,
              showScale: true,
              chequeStyle: true,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField), '1500000');
      await tester.pump();
      expect(find.text('1.5M'), findsOneWidget);
      expect(find.textContaining('only'), findsOneWidget);
    });
  });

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
