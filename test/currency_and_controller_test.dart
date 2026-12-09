import 'package:flutter_test/flutter_test.dart';
import 'package:money_words_field/money_words_field.dart';

void main() {
  group('Currency', () {
    test('lookup and factors', () {
      expect(Currency.byCode('usd'), Currency.usd);
      expect(Currency.byCode('xxx'), isNull);
      expect(Currency.kwd.minorFactor, 1000);
      expect(Currency.jpy.minorFactor, 1);
      final codes = Currency.common.map((c) => c.code).toSet();
      expect(codes.length, Currency.common.length);
    });
  });

  group('convertMinor', () {
    test('Toman and Rial', () {
      expect(convertMinor(5, Currency.irt, Currency.irr), 50);
      expect(convertMinor(55, Currency.irr, Currency.irt), 5);
      expect(canConvert(Currency.irt, Currency.irr), isTrue);
    });

    test('without a rate the numeric amount is kept', () {
      expect(convertMinor(10000, Currency.usd, Currency.eur), 10000);
      expect(convertMinor(10000, Currency.usd, Currency.jpy), 100);
      expect(canConvert(Currency.usd, Currency.eur), isFalse);
    });

    test('with a rate', () {
      expect(
        convertMinor(10000, Currency.usd, Currency.eur, rate: (a, b) => 0.9),
        9000,
      );
    });
  });

  group('MoneyFieldController', () {
    test('minor and money', () {
      final c = MoneyFieldController(value: Currency.usd.of(12.34));
      expect(c.minor, 1234);
      expect(c.currency, Currency.usd);
      expect(c.money, const Money(1234, Currency.usd));
    });

    test('switching Toman/Rial converts', () {
      final c = MoneyFieldController(value: const Money(150000, Currency.irt));
      c.currency = Currency.irr;
      expect(c.minor, 1500000);
      c.currency = Currency.irt;
      expect(c.minor, 150000);
    });

    test('uses the exchange rate when switching', () {
      final c = MoneyFieldController(
        value: Currency.usd.of(100),
        exchangeRate: (from, to) => 0.5,
      );
      c.currency = Currency.eur;
      expect(c.money, Currency.eur.of(50));
    });

    test('add clamps to max', () {
      final c = MoneyFieldController(currency: Currency.usd);
      c.minor = 900;
      c.add(500, maxMinor: 1000);
      expect(c.minor, 1000);
    });

    test('notifies only on real changes', () {
      final c = MoneyFieldController(currency: Currency.usd);
      var calls = 0;
      c.addListener(() => calls++);
      c.minor = null;
      c.currency = Currency.usd;
      expect(calls, 0);
      c.minor = 5;
      c.clear();
      expect(calls, 2);
      expect(c.money, isNull);
    });
  });
}
