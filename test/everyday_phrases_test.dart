import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

/// The amount read in major units, or null.
String? read(String text, Currency currency) =>
    AmountReader.read(text, currency: currency)?.toApiString(trimZeros: true);

/// Every reading, in major units.
List<String> readings(String text, Currency currency) => [
      for (final m in AmountReader.readings(text, fallback: currency))
        m.toApiString(trimZeros: true),
    ];

void main() {
  group('Persian phrasing', () {
    test('تومن alone: as written, or thousands as people say it', () {
      expect(readings('دو تومن', Currency.irt), ['2', '2000']);
      expect(readings('صد تومن', Currency.irt), ['100', '100000']);
      expect(readings('۲ تومن', Currency.irt), ['2', '2000']);
      expect(
        read('دو تومن', Currency.irt),
        isNull,
        reason: 'ask, do not guess',
      );
    });

    test('تومن from a larger number needs no question', () {
      expect(read('۲۵۰ هزار تومن', Currency.irt), '250000');
      expect(read('۲۵۰ هزار ت', Currency.irt), '250000');
      expect(read('۲۵۰ ت', Currency.irt), isNull);
      expect(readings('۲۵۰ ت', Currency.irt), ['250', '250000']);
    });

    test('short forms of تومن and میلیون', () {
      expect(read('۲ میلیون ت', Currency.irt), '2000000');
      expect(read('۵ میل', Currency.irt), '5000000');
      expect(read('۵ میل تومن', Currency.irt), '5000000');
    });

    test('ربع and سه چهارم', () {
      expect(read('ربع میلیون', Currency.irt), '250000');
      expect(read('سه چهارم میلیون', Currency.irt), '750000');
      expect(read('ربع میلیون تومن', Currency.irt), '250000');
    });

    test('filler words around the amount', () {
      expect(read('به مبلغ دو میلیون تومان', Currency.irt), '2000000');
      expect(read('مبلغ ۲ میلیون تومان می‌باشد', Currency.irt), '2000000');
    });

    test('common misspellings of numbers', () {
      expect(read('سی صد هزار', Currency.irt), '300000');
      expect(read('هشصد هزار', Currency.irt), '800000');
      expect(read('دیویست هزار', Currency.irt), '200000');
      expect(read('هیژده هزار', Currency.irt), '18000');
    });

    test('همت is a trillion', () {
      expect(read('۱۰ همت', Currency.irt), '10000000000000');
      expect(read('ده همت', Currency.irt), '10000000000000');
    });
  });

  group('English phrasing', () {
    test('grand, bucks, mil, mill', () {
      expect(read('5 grand', Currency.usd), '5000');
      expect(read('20 bucks', Currency.usd), '20');
      expect(read('1.5 mil', Currency.usd), '1500000');
      expect(read('1.5 mill', Currency.usd), '1500000');
    });

    test('cents', () {
      expect(read('99¢', Currency.usd), '0.99');
      expect(read('50c', Currency.usd), '0.5');
    });

    test('fractions and point', () {
      expect(read('a quarter million', Currency.usd), '250000');
      expect(read('three quarters of a million', Currency.usd), '750000');
      expect(read('one point five million', Currency.usd), '1500000');
      expect(read('two point five', Currency.usd), '2.5');
      expect(read('2½ million', Currency.usd), '2500000');
      expect(read('½ million', Currency.usd), '500000');
    });

    test('a percentage is still not an amount', () {
      expect(read('10%', Currency.usd), isNull);
    });
  });
}
