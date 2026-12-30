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
  smartFieldTests();
  directionTests();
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

    test('no rate between two currencies is an error, not a wrong sum', () {
      expect(
        () => [const Money(100, Currency.usd)].total(Currency.eur),
        throwsArgumentError,
      );
    });

    test('Rial and Toman need no rate and round once', () {
      final sum = [
        const Money(5, Currency.irr),
        const Money(5, Currency.irr),
      ].total(Currency.irt);
      expect(sum, const Money(1, Currency.irt));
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

void smartFieldTests() {
  for (final smart in [false, true]) {
    testWidgets('minus key and typing with smartInput: $smart', (t) async {
      final c = MoneyFieldController(
        currency: Currency.irt,
        allowNegative: true,
      );
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyWordsField(controller: c, smartInput: smart),
          ),
        ),
      );
      if (!smart) {
        final keyboard = t.widget<TextField>(find.byType(TextField));
        expect(keyboard.keyboardType.signed, isTrue);
      }
      String shown() =>
          t.widget<TextField>(find.byType(TextField)).controller!.text;
      var text = '';
      await t.showKeyboard(find.byType(TextField));
      for (final key in '-5000'.split('')) {
        text = shown() + key;
        t.testTextInput.updateEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );
        await t.pump();
      }
      expect(c.money, const Money(-5000, Currency.irt));
      expect(shown().replaceAll(RegExp('[^-,،٬۰-۹0-9]'), ''), shown());
      expect(shown().length, 6, reason: 'grouped: ${shown()}');

      // Pasting a whole negative number is grouped too.
      await t.enterText(find.byType(TextField), '');
      await t.enterText(find.byType(TextField), '-1234567');
      await t.pump();
      expect(c.money, const Money(-1234567, Currency.irt));
      expect(shown().length, 10, reason: 'grouped: ${shown()}');
    });
  }
}

void directionTests() {
  testWidgets('a Persian minus stays on the left of the number', (t) async {
    final c = MoneyFieldController(currency: Currency.irt, allowNegative: true);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              MoneyWordsField(controller: c, language: WordsLanguage.fa),
              const MoneyText(
                Money(-5000, Currency.irt),
                language: WordsLanguage.fa,
                showWords: false,
              ),
            ],
          ),
        ),
      ),
    );
    EditableText editable() => t.widget(find.byType(EditableText));
    expect(editable().textDirection, TextDirection.rtl);
    await t.enterText(find.byType(TextField), '-5000');
    await t.pump();
    expect(editable().textDirection, TextDirection.ltr);
    expect(editable().textAlign, TextAlign.right);
    expect(find.text('\u200E-۵,۰۰۰ تومان'), findsOneWidget);
  });

  testWidgets('decimals typed after a minus stay grouped', (t) async {
    final c = MoneyFieldController(currency: Currency.usd, allowNegative: true);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MoneyWordsField(controller: c, smartInput: true),
        ),
      ),
    );
    await t.showKeyboard(find.byType(TextField));
    String shown() =>
        t.widget<EditableText>(find.byType(EditableText)).controller.text;
    for (final key in '-1250.50'.split('')) {
      final text = shown() + key;
      t.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        ),
      );
      await t.pump();
    }
    expect(shown(), '-1,250.50');
    expect(c.money, const Money(-125050, Currency.usd));
  });
}
