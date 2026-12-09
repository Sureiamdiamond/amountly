import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_words_field/money_words_field.dart';

void main() {
  group('Digits', () {
    test('toLatin converts Persian and Arabic-Indic digits and separators', () {
      expect(Digits.toLatin('۱٬۲۵۰٫۵۰'), '1,250.50');
      expect(Digits.toLatin('٠١٢٣٤٥٦٧٨٩'), '0123456789');
      expect(Digits.toLatin('abc ۱۲ def'), 'abc 12 def');
    });

    test('separators can be left alone', () {
      expect(Digits.toLatin('۱٫۵', separators: false), '1٫5');
    });

    test('toPersian and string extensions', () {
      expect(Digits.toPersian('0912'), '۰۹۱۲');
      expect(Digits.toPersian('1,5.5', separators: true), '۱٬۵٫۵');
      expect('۱۲۳'.latinDigits, '123');
      expect('123'.persianDigits, '۱۲۳');
    });

    test('hasNonLatin', () {
      expect(Digits.hasNonLatin('12'), isFalse);
      expect(Digits.hasNonLatin('1۲'), isTrue);
    });
  });

  group('Money API helpers', () {
    test('toApiString never has Persian digits or separators', () {
      expect(const Money(123450, Currency.usd).toApiString(), '1234.50');
      expect(
        const Money(123450, Currency.usd).toApiString(trimZeros: true),
        '1234.5',
      );
      expect(const Money(1500000, Currency.irt).toApiString(), '1500000');
      expect(const Money(1234567, Currency.kwd).toApiString(), '1234.567');
    });

    test('toJson', () {
      expect(
        const Money(123450, Currency.usd).toJson(),
        {
          'amount': '1234.50',
          'minor': 123450,
          'currency': 'USD',
          'decimals': 2
        },
      );
    });

    test('tryParse accepts Persian digits', () {
      expect(Money.tryParse('۱٬۲۳۴٫۵', Currency.usd)?.minor, 123450);
      expect(Money.tryParse('abc', Currency.usd), isNull);
    });
  });

  group('controller and field', () {
    test('apiValue is Latin even for a Persian field', () {
      final c = MoneyFieldController(currency: Currency.irt)..minor = 1500000;
      expect(c.apiValue, '1500000');
      expect(c.toJson()!['currency'], 'IRT');
      c.clear();
      expect(c.apiValue, isNull);
    });

    testWidgets('Persian field shows Persian digits, apiValue is Latin',
        (tester) async {
      final c = MoneyFieldController(currency: Currency.irt);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyWordsField(
              language: WordsLanguage.fa,
              controller: c,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField), '۱۲۵۰۰۰۰');
      await tester.pump();
      expect(find.text('۱,۲۵۰,۰۰۰'), findsOneWidget);
      expect(c.apiValue, '1250000');
    });
  });

  group('formatters', () {
    test('LatinDigitsInputFormatter keeps the selection', () {
      const formatter = LatinDigitsInputFormatter();
      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '۰۹۱۲',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      expect(result.text, '0912');
      expect(result.selection.baseOffset, 4);
    });

    test('PersianDigitsInputFormatter + latinText', () {
      const formatter = PersianDigitsInputFormatter();
      final controller = TextEditingController();
      controller.value = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '0912'),
      );
      expect(controller.text, '۰۹۱۲');
      expect(controller.latinText, '0912');
    });
  });
}
