import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';
import 'package:amountly/src/smart_input.dart';

TextEditingValue typed(String text) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );

void main() {
  widgetTests();
  group('allowNegative', () {
    test('the digit formatter keeps a leading minus only when allowed', () {
      const allowed = AmountInputFormatter(allowNegative: true);
      const plain = AmountInputFormatter();
      final dashed = allowed.formatEditUpdate(
        typed('5'),
        typed('-5000'),
      );
      expect(dashed.text, '-5,000');
      expect(plain.formatEditUpdate(typed('5'), typed('-5000')).text, '5,000');
    });

    test('the controller accepts a negative value only when allowed', () {
      final c = MoneyFieldController(
        value: const Money(-500, Currency.usd),
        allowNegative: true,
      );
      expect(c.money, const Money(-500, Currency.usd));
      c.minorBig = BigInt.from(-1);
      expect(c.minorBig, BigInt.from(-1));
    });

    test('smart input reads a negative amount only when allowed', () {
      final allowed = smartReadings(
        'minus five',
        current: Currency.usd,
        selectable: [Currency.usd],
        allowNegative: true,
      );
      expect(allowed.single.money, const Money(-500, Currency.usd));

      final plain = smartReadings(
        'minus five',
        current: Currency.usd,
        selectable: [Currency.usd],
      );
      expect(plain, isEmpty);
    });
  });

  group('MoneyTotal', () {
    test('adds amounts in one currency', () {
      final total = [
        const Money(1200, Currency.usd),
        const Money(350, Currency.usd),
      ].total(Currency.usd);
      expect(total, const Money(1550, Currency.usd));
      expect(total.toWords(language: WordsLanguage.en), isNotEmpty);
    });

    test('an empty list is zero', () {
      expect(<Money>[].total(Currency.irt), Money.zero(Currency.irt));
    });

    test('mixed currencies convert first', () {
      ExchangeRate rate = (from, to) =>
          from == Currency.usd && to == Currency.irt ? 60000 : null;
      final total = [
        const Money(100, Currency.usd),
        const Money(60000, Currency.irt),
      ].total(Currency.irt, rate: rate);
      expect(total, const Money(120000, Currency.irt));
    });
  });
}

void widgetTests() {
  testWidgets('typing a minus sign keeps a negative amount when allowed',
      (t) async {
    final c = MoneyFieldController(currency: Currency.usd, allowNegative: true);
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
          body: MoneyWordsField(controller: c, showCurrencyPicker: false)),
    ));
    await t.enterText(find.byType(TextField), '-5');
    await t.pump();
    expect(c.money, const Money(-500, Currency.usd));
  });
}
