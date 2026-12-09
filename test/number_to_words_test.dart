import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

String en(int n, {bool british = false}) =>
    NumberToWords.convert(n, language: WordsLanguage.en, britishAnd: british);

String fa(int n) => NumberToWords.convert(n, language: WordsLanguage.fa);

String moneyEn(int minor, Currency c) =>
    NumberToWords.money(Money(minor, c), language: WordsLanguage.en);

String moneyFa(int minor, Currency c) =>
    NumberToWords.money(Money(minor, c), language: WordsLanguage.fa);

void main() {
  group('English numbers', () {
    test('basics', () {
      expect(en(0), 'zero');
      expect(en(13), 'thirteen');
      expect(en(21), 'twenty-one');
      expect(en(100), 'one hundred');
      expect(en(101), 'one hundred one');
      expect(en(1000), 'one thousand');
      expect(
        en(1234567),
        'one million two hundred thirty-four thousand five hundred sixty-seven',
      );
      expect(en(1000000000), 'one billion');
      expect(en(-5), 'minus five');
    });

    test('British "and"', () {
      expect(en(105, british: true), 'one hundred and five');
      expect(en(1005, british: true), 'one thousand and five');
      expect(en(1100, british: true), 'one thousand one hundred');
      expect(en(100005, british: true), 'one hundred thousand and five');
      expect(en(1000000, british: true), 'one million');
    });

    test('web-safe int limit and beyond (BigInt)', () {
      expect(
        en(9007199254740991),
        'nine quadrillion seven trillion one hundred ninety-nine billion '
        'two hundred fifty-four million seven hundred forty thousand '
        'nine hundred ninety-one',
      );
      expect(
        NumberToWords.convertBig(
          BigInt.parse('1000000000000000000000'),
          language: WordsLanguage.en,
        ),
        'one sextillion',
      );
    });

    test('largest supported value is 36 digits', () {
      final max = NumberToWords.maxSupportedBig;
      expect(max.toString().length, NumberToWords.maxDigits);
      expect(
        NumberToWords.convertBig(max, language: WordsLanguage.en),
        startsWith('nine hundred ninety-nine decillion'),
      );
      expect(
        () => NumberToWords.convertBig(max + BigInt.one),
        throwsRangeError,
      );
    });
  });

  group('Persian numbers', () {
    test('basics', () {
      expect(fa(0), 'صفر');
      expect(fa(21), 'بیست و یک');
      expect(fa(1000), 'هزار');
      expect(fa(1500), 'هزار و پانصد');
      expect(fa(2000), 'دو هزار');
      expect(fa(1001000), 'یک میلیون و یک هزار');
      expect(
        fa(1234567),
        'یک میلیون و دویست و سی و چهار هزار و پانصد و شصت و هفت',
      );
      expect(fa(-5), 'منفی پنج');
    });

    test('cheque style keeps "یک" before هزار', () {
      expect(
        NumberToWords.convert(1000, omitOneBeforeThousand: false),
        'یک هزار',
      );
    });
  });

  group('Money in English', () {
    test('dollars and cents', () {
      expect(
        moneyEn(12345, Currency.usd),
        'one hundred twenty-three dollars and forty-five cents',
      );
      expect(moneyEn(100, Currency.usd), 'one dollar');
      expect(moneyEn(1, Currency.usd), 'one cent');
      expect(moneyEn(0, Currency.usd), 'zero dollars');
      expect(moneyEn(50, Currency.usd), 'fifty cents');
    });

    test('irregular plurals and other currencies', () {
      expect(moneyEn(101, Currency.gbp), 'one pound and one penny');
      expect(moneyEn(102, Currency.gbp), 'one pound and two pence');
      expect(moneyEn(500, Currency.jpy), 'five hundred yen');
      expect(moneyEn(200, Currency.brl), 'two reais');
      expect(
        moneyEn(1500, Currency.kwd),
        'one Kuwaiti dinar and five hundred fils',
      );
      expect(
        moneyEn(1500000, Currency.irt),
        'one million five hundred thousand tomans',
      );
    });

    test('negative', () {
      expect(moneyEn(-250, Currency.eur), 'minus two euros and fifty cents');
    });
  });

  group('Money in Persian', () {
    test('examples', () {
      expect(
        moneyFa(12345, Currency.usd),
        'صد و بیست و سه دلار و چهل و پنج سنت',
      );
      expect(moneyFa(1500000, Currency.irt), 'یک میلیون و پانصد هزار تومان');
      expect(moneyFa(5, Currency.aed), 'پنج فلس');
      expect(moneyFa(10000, Currency.eur), 'صد یورو');
    });
  });

  group('extensions', () {
    test('toWords and Currency.of', () {
      expect(
        const Money(1234, Currency.usd).toWords(language: WordsLanguage.en),
        'twelve dollars and thirty-four cents',
      );
      expect(Currency.usd.of(12.34), const Money(1234, Currency.usd));
    });
  });
}
