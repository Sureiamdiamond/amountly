import 'package:flutter_test/flutter_test.dart';
import 'package:money_words_field/money_words_field.dart';

void main() {
  group('Money operators', () {
    test('add, subtract, multiply, negate', () {
      const a = Money(1050, Currency.usd);
      const b = Money(250, Currency.usd);
      expect(a + b, const Money(1300, Currency.usd));
      expect(a - b, const Money(800, Currency.usd));
      expect(b * 3, const Money(750, Currency.usd));
      expect(-a, const Money(-1050, Currency.usd));
      expect((-a).abs(), a);
    });

    test('comparison', () {
      const a = Money(100, Currency.usd);
      const b = Money(200, Currency.usd);
      expect(a < b, isTrue);
      expect(a <= a, isTrue);
      expect(b > a, isTrue);
      expect(b >= b, isTrue);
      expect([b, a]..sort(), [a, b]);
    });

    test('different currencies throw', () {
      const usd = Money(100, Currency.usd);
      const eur = Money(100, Currency.eur);
      expect(() => usd + eur, throwsArgumentError);
      expect(() => usd < eur, throwsArgumentError);
    });

    test('zero helpers', () {
      expect(Money.zero(Currency.usd).isZero, isTrue);
      expect(const Money(-1, Currency.usd).isNegative, isTrue);
    });

    test('toWords shortcut', () {
      const m = Money(1234, Currency.usd);
      expect(
        m.toWords(language: WordsLanguage.en),
        'twelve dollars and thirty-four cents',
      );
      expect(
        m.toWords(language: WordsLanguage.en),
        NumberToWords.money(m, language: WordsLanguage.en),
      );
    });
  });

  group('MoneyValidators', () {
    const low = Money(1000, Currency.irt);
    const high = Money(5000, Currency.irt);

    test('required', () {
      final v = MoneyValidators.required('req');
      expect(v(null), 'req');
      expect(v(low), isNull);
    });

    test('min, max, range', () {
      expect(
          MoneyValidators.min(low, 'lo')(const Money(999, Currency.irt)), 'lo');
      expect(MoneyValidators.min(low, 'lo')(low), isNull);
      expect(MoneyValidators.max(high, 'hi')(const Money(5001, Currency.irt)),
          'hi');
      final r = MoneyValidators.range(low, high, 'rng');
      expect(r(const Money(999, Currency.irt)), 'rng');
      expect(r(const Money(5001, Currency.irt)), 'rng');
      expect(r(const Money(3000, Currency.irt)), isNull);
      expect(r(null), isNull);
    });

    test('other currency is skipped', () {
      expect(
          MoneyValidators.min(low, 'lo')(const Money(1, Currency.usd)), isNull);
    });

    test('multipleOf and positive', () {
      final m = MoneyValidators.multipleOf(1000, 'step');
      expect(m(const Money(2500, Currency.irt)), 'step');
      expect(m(const Money(3000, Currency.irt)), isNull);
      expect(() => MoneyValidators.multipleOf(0, 'x'), throwsArgumentError);
      final p = MoneyValidators.positive('pos');
      expect(p(const Money(0, Currency.irt)), 'pos');
      expect(p(low), isNull);
    });

    test('all returns the first failure', () {
      final v = MoneyValidators.all([
        MoneyValidators.required('req'),
        MoneyValidators.min(low, 'lo'),
        MoneyValidators.multipleOf(1000, 'step'),
      ]);
      expect(v(null), 'req');
      expect(v(const Money(500, Currency.irt)), 'lo');
      expect(v(const Money(1500, Currency.irt)), 'step');
      expect(v(const Money(2000, Currency.irt)), isNull);
    });
  });
}
