import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

const irt = Currency.irt;
const irr = Currency.irr;
const usd = Currency.usd;
const eur = Currency.eur;
const kwd = Currency.kwd;

/// The amount read in major units, or null.
String? read(String text, [Currency currency = irt]) =>
    AmountReader.read(text, currency: currency)?.toApiString(trimZeros: true);

List<String> readings(String text, [Currency currency = irt]) => [
      for (final m in AmountReader.readings(text, fallback: currency)) '$m',
    ];

void expectAll(Map<String, String?> cases, [Currency currency = irt]) {
  cases.forEach((text, expected) {
    expect(read(text, currency), expected, reason: '"$text"');
  });
}

void main() {
  group('Persian', () {
    test('words', () {
      expectAll({
        'صفر تومان': '0',
        'پنج هزار تومان': '5000',
        'هزار تومان': '1000',
        'یک میلیون و پانصد هزار تومان': '1500000',
        'صد و بیست و سه هزار و چهارصد و پنجاه و شش تومان': '123456',
        'دو میلیون و سیصد و پنجاه هزار': '2350000',
        'هزار و دویست میلیارد تومان': '1200000000000',
        'صد و پنجاه هزار میلیارد': '150000000000000',
        'دو میلیون و هزار تومان': '2001000',
        'منفی دو هزار تومان': '-2000',
      });
    });

    test('half', () {
      expectAll({
        'نیم میلیون': '500000',
        'دو و نیم میلیون': '2500000',
        '۲ و نیم میلیون تومان': '2500000',
        'دو میلیون و نیم': '2500000',
        'یک میلیارد و نیم تومان': '1500000000',
        'بیست هزار و نیم': '20500',
        'دو و نیم': null, // of what?
        'دو نیم': null,
      });
    });

    test('digits and words together', () {
      expectAll({
        '۲ میلیون و ۵۰۰ هزار تومان': '2500000',
        '2 میلیون 500 هزار': '2500000',
        '۲ هزار و ۵۰۰': '2500',
        '2.5 میلیون': '2500000',
        '۲٫۵ میلیون': '2500000',
        '۲/۵ میلیون': '2500000',
        '2,5 میلیون': '2500000',
        '2,500 میلیون': '2500000000',
        '2,000,000 و 500 هزار': '2500000',
        '۵ صد هزار': '500000',
        '500K': '500000',
        '2m تومان': '2000000',
      });
    });

    test('the way people type', () {
      expectAll({
        'صدوپنجاه هزار': '150000',
        'صد‌و‌پنجاه‌هزار‌تومان': '150000', // half-spaces
        '500هزارتومن': '500000',
        'پونصد هزار تومن': '500000',
        'شیشصد و شونزده هزار': '616000',
        'یه میلیون تومن': '1000000',
        'دو ملیون': '2000000',
        'يك ميليون و پانصد هزار تومان': '1500000', // Arabic ي ك
        'سی‌صد هزار': '300000',
        'سه صد هزار': '300000',
        'یکصد هزار تومان': '100000',
        'صد بیست پنج هزار': '125000',
        '\u200f۲ میلیون\u200f تومان': '2000000', // direction marks
        'دوهزاروپانصد تومان': '2500',
        '  2   میلیون  ': '2000000',
      });
    });

    test('words around the amount', () {
      expectAll({
        'مبلغ: ۲٬۵۰۰٬۰۰۰ تومان': '2500000',
        'فقط صد هزار تومان': '100000',
        'مبلغ کل ۲ میلیون': '2000000',
        '«فقط دو میلیون تومان تمام»': '2000000',
        'حدود ۳ میلیون تومن.': '3000000',
        'تومان ۵۰۰٬۰۰۰': '500000',
      });
    });
  });

  group('English', () {
    test('words', () {
      expectAll({
        'zero': '0',
        'twelve dollars and thirty-four cents': '12.34',
        'one million two hundred fifty thousand dollars': '1250000',
        'a hundred and twenty': '120',
        'one thousand and five': '1005',
        'fifteen hundred dollars': '1500',
        'twenty-five hundred': '2500',
        'two and a half million': '2500000',
        'half a million dollars': '500000',
        'a million and a half': '1500000',
        '2 and a half million': '2500000',
        'Two Million Five Hundred': '2000500',
        '99 cents': '0.99',
        '5 dollars & 5 cents': '5.05',
        'minus five dollars': '-5',
        'nineteen ninety': null,
        'five dollars and 150 cents': null,
      }, usd);
    });

    test('short forms', () {
      expectAll({
        '1.5m': '1500000',
        r'$1.5M': '1500000',
        '500k': '500000',
        '2 bn': '2000000000',
        '1.2 trillion': '1200000000000',
        '3T': '3000000000000',
        '5MM': '5000000',
        'k': null,
        'two k': null,
      }, usd);
      expect(read('5 lakh', Currency.inr), '500000');
      expect(read('2 crore 50 lakh', Currency.inr), '25000000');
      expect(read('Rs. 1,50,000/-', Currency.pkr), '150000');
    });
  });

  group('separators', () {
    test('of other countries', () {
      expect(read('1.234,56 €', eur), '1234.56');
      expect(read('1.250 €', eur), '1250');
      expect(read('1 250 000,50', eur), '1250000.5');
      expect(read('1\u202f250\u00a0000 kr', Currency.sek), '1250000');
      expect(read("1'234'567.50", Currency.chf), '1234567.5');
      expect(read('12,34,567', Currency.inr), '1234567');
      expect(read('CHF 15.–', Currency.chf), '15');
      expect(read('1.234,56', usd), '1234.56');
      expect(read('1,234.56', eur), '1234.56');
    });

    test('of Iran', () {
      expectAll({
        '۲٬۵۰۰٬۰۰۰': '2500000',
        '2.500.000 تومان': '2500000',
        '2/500/000 ریال': '250000',
        '500/000 تومان': '500000',
        '250.000 تومان': '250000',
        '1,250,000.00 IRR': '125000',
        '۲٫۵۰۰٫۰۰۰ تومان': '2500000',
        '#۲٬۵۰۰٬۰۰۰#': '2500000',
        '=۲٬۵۰۰٬۰۰۰=': '2500000',
      });
    });

    test('three decimals', () {
      expect(read('1.250 KD', kwd), '1.25');
      expect(read('1,250.500', kwd), '1250.5');
      expect(read('1,250', kwd), '1250');
    });

    test('follow the field when it is set up differently', () {
      Money? european(String t) => AmountReader.read(
            t,
            currency: usd,
            thousandsSeparator: '.',
            decimalSeparator: ',',
          );
      expect(european('12.500'), usd.of(12500));
      expect(european('12,5'), usd.of(12.5));
    });
  });

  group('currency', () {
    test('Toman and Rial convert', () {
      expect(read('25,000,000 ریال'), '2500000');
      expect(read('IRR 25,000,000'), '2500000');
      expect(read('۲٬۵۰۰٬۰۰۰ تومان', irr), '25000000');
      expect(read('2.5 million tomans', irr), '25000000');
      expect(read('25 ریال'), '2'); // rounds down, like convertTo
    });

    test('others need a rate', () {
      expect(read('€50', usd), isNull);
      expect(
        AmountReader.read('€50', currency: usd, rate: (a, b) => 1.1),
        usd.of(55),
      );
    });

    test('names, codes and symbols', () {
      final cases = <String, Money>{
        r'US$ 5': usd.of(5),
        r'CA$5': Currency.cad.of(5),
        '5 دلار کانادا': Currency.cad.of(5),
        'five Canadian dollars': Currency.cad.of(5),
        '5 دلار آمریکا': usd.of(5),
        'پنج یورو': eur.of(5),
        '£5': Currency.gbp.of(5),
        '5 د.إ': Currency.aed.of(5),
        'Dhs 5': Currency.aed.of(5),
        '5 ریال سعودی': Currency.sar.of(5),
        '5 TL': Currency.tryLira.of(5),
        '₩5,000': Currency.krw.of(5000),
        '5 rubles 50 kopecks': Currency.rub.of(5.5),
        r'$5 CAD': Currency.cad.of(5),
        '5 ریال قطر و 20 درهم': Currency.qar.of(5.2),
      };
      cases.forEach((text, money) {
        expect(AmountReader.readings(text), [money], reason: text);
      });
    });

    test('a shared name goes to the field, then to the list', () {
      List<Money> of(String t, Currency field, List<Currency> offered) =>
          AmountReader.readings(t, fallback: field, currencies: offered);
      expect(of('5 dollars', Currency.aud, [Currency.aud]), [
        Currency.aud.of(5),
      ]);
      expect(of('5 دینار', usd, [usd, kwd]), [kwd.of(5)]);
      expect(of('5 ریال', Currency.sar, [Currency.sar]), [Currency.sar.of(5)]);
      expect(of('5 ریال', usd, [usd, irt]), [irr.of(5)]);
      expect(of(r'5$', irt, [irt, usd, Currency.cad]), [usd.of(5)]);
      expect(of(r'5$', irt, [irt, Currency.aud, Currency.cad]), [
        Currency.aud.of(5),
        Currency.cad.of(5),
      ]);
    });

    test('unknown currencies are never mistaken for known ones', () {
      for (final t in [r'HK$100', r'NZ$ 100', '100 ₿', '100 pesos', '₫5000']) {
        expect(AmountReader.readings(t, fallback: usd), isEmpty, reason: t);
      }
    });

    test('your own currencies', () {
      const coin = Currency(
        code: 'COIN',
        symbol: '🪙',
        nameFa: 'سکه بازی',
        nameEn: 'Game coin',
        unitFa: 'سکه',
        unitEn: 'coin',
        unitPluralEn: 'coins',
        decimals: 0,
      );
      for (final t in ['1.5k coins', '🪙 1,500', 'هزار و پانصد سکه']) {
        expect(
          AmountReader.readings(t, currencies: const [coin]),
          [coin.of(1500)],
          reason: t,
        );
      }
    });

    test('contradictions', () {
      expect(read('5 dollars euros', usd), isNull);
      expect(read('5 dollars 20 pence', usd), isNull);
      expect(read('5 هزار تومان و 500 ریال'), isNull);
    });
  });

  group('written twice', () {
    test('both must agree', () {
      expectAll({
        '2,500,000 (دو میلیون و پانصد هزار) تومان': '2500000',
        'مبلغ 25,000,000 ریال (دو میلیون و پانصد هزار تومان)': '2500000',
        '25,000,000 ریال معادل 2,500,000 تومان': '2500000',
        '2,500,000 (تومان)': '2500000',
        'مبلغ 25,000,000 ریال (دو میلیون تومان)': null,
        '2,500,000 (بیعانه)': null,
        r'$100 (90 euros)': null,
      });
      expect(read('100 (one hundred) dollars', usd), '100');
      expect(read('100 (two hundred) dollars', usd), isNull);
    });

    test('the second one settles an unclear one', () {
      expect(read('2,500,000 (دو میلیون و پانصد) تومان'), '2500000');
      expect(read('2,000,500 (دو میلیون و پانصد) تومان'), '2000500');
      expect(read('12.500 (twelve thousand five hundred)', usd), '12500');
    });
  });

  group('two meanings', () {
    test('a scale left out in speech', () {
      expect(readings('دو میلیون و پانصد'), ['2,500,000 IRT', '2,000,500 IRT']);
      expect(readings('۲ میلیون و ۳۵۰ تومن'), [
        '2,350,000 IRT',
        '2,000,350 IRT',
      ]);
      expect(readings('یک میلیارد و دویست'), [
        '1,200,000,000 IRT',
        '1,000,000,200 IRT',
      ]);
      expect(readings('1 crore 50', Currency.inr), [
        '15,000,000.00 INR',
        '10,000,050.00 INR',
      ]);
      expect(read('دو میلیون و پانصد'), isNull);
      // Below a million nobody drops anything.
      expect(read('دو هزار و پانصد'), '2500');
    });

    test('a separator that may be either', () {
      expect(readings('12.500', usd), ['12.50 USD', '12,500.00 USD']);
      expect(readings('2.500 میلیون'), ['2,500,000 IRT', '2,500,000,000 IRT']);
      expect(readings('1,250.000'), ['1,250 IRT', '1,250,000 IRT']);
      // 12.345 dollars is neither 12.34 nor surely 12,345.
      expect(readings('12.345', usd), isEmpty);
    });

    test('a currency name that fits several', () {
      expect(readings('500 دینار'), ['500.000 KWD', '500 IQD']);
      expect(readings('¥500', usd), ['500 JPY', '500.00 CNY']);
      expect(readings('¥12.50', usd), ['12.50 CNY']); // yen has no decimals
    });

    test('half after a thousand', () {
      expect(readings('two thousand and a half', usd), [
        '2,500.00 USD',
        '2,000.50 USD',
      ]);
    });
  });

  test('anything else is not an amount', () {
    for (final t in [
      '', ' ', 'abc', 'تومان', r'$', 'و', 'and', '-', '.', '()', //
      'دو میلیون و', 'میلیون و و هزار', 'پنج و صد', 'سه هزار و دو هزار',
      'هزار هزار', 'پنج شش', '5 6', '10-20', '10%', '12:30',
      '1405/10/01', '2026-12-22', '0912 345 6789', '09123456789',
      '6037 9912 3456 7890', '6037-9912-3456-7890', 'IR06 0120 0000',
      '500T', '1.2.3', '1,23,4', '12,3456,789', '1..5', '5 مگابایت',
      'دو میلیون به حساب علی', 'سیصدم', 'یکم', '1.5 هزارم',
      'دو میلیون و پنج میلیون', '5-', '--5', '+-5', '5+5', '5*5e3',
    ]) {
      expect(AmountReader.readings(t, fallback: irt), isEmpty, reason: '"$t"');
    }
    expect(AmountReader.readings('5' * 1001, fallback: irt), isEmpty);
    expect(AmountReader.readings('5' * 40, fallback: irt), isEmpty);
    expect(AmountReader.readings('500'), isEmpty); // no currency, no fallback
  });

  group('reads back what the package writes', () {
    final random = Random(20261222);

    /// Amounts of every size, with and without a fraction.
    Iterable<Money> samples(Currency c) sync* {
      for (final n in [0, 1, 7, 10, 19, 20, 21, 99, 100, 101, 110, 999]) {
        yield c.of(n);
      }
      for (var digits = 3; digits <= 36; digits++) {
        for (var k = 0; k < 6; k++) {
          var text = '${random.nextInt(9) + 1}';
          while (text.length < digits) {
            // Zeros in the middle are where grouping goes wrong.
            text += random.nextBool() ? '0' : '${random.nextInt(10)}';
          }
          final major = BigInt.parse(text);
          final minor = random.nextBool()
              ? BigInt.zero
              : BigInt.from(random.nextInt(c.minorFactor));
          yield Money.fromBigInt(
            major * BigInt.from(c.minorFactor) + minor,
            c,
          );
        }
      }
    }

    /// Persian amounts like 2,000,500 have a second, spoken meaning.
    bool unclear(Money m) {
      final major = m.majorBig;
      final units = (major % BigInt.from(1000)).toInt();
      final thousands = (major ~/ BigInt.from(1000) % BigInt.from(1000));
      return units != 0 && thousands == BigInt.zero && major > BigInt.from(999);
    }

    for (final c in Currency.common) {
      test('${c.code} in words', () {
        for (final m in samples(c)) {
          for (final british in [true, false]) {
            final words = m.toWords(
              language: WordsLanguage.en,
              britishAnd: british,
              chequeStyle: british,
            );
            expect(AmountReader.read(words, currency: c), m, reason: words);
          }
          for (final omit in [true, false]) {
            final words = m.toWords(
              omitOneBeforeThousand: omit,
              chequeStyle: !omit,
            );
            final all = AmountReader.readings(words, fallback: c);
            expect(all, contains(m), reason: words);
            expect(all.length, unclear(m) ? 2 : 1, reason: words);
          }
        }
      });
    }

    test('small units alone', () {
      for (final c in Currency.common.where((c) => c.decimals > 0)) {
        for (final minor in [1, 2, c.minorFactor ~/ 2, c.minorFactor - 1]) {
          final m = Money(minor, c);
          for (final language in WordsLanguage.values) {
            final words = m.toWords(language: language);
            // On its own a dirham is a currency, not a hundredth of a riyal.
            final expected = c == Currency.qar ? null : m;
            expect(
              AmountReader.read(words, currency: c),
              expected,
              reason: words,
            );
          }
        }
      }
    });

    test('in digits, short and as an API value', () {
      for (final c in Currency.common) {
        for (final m in samples(c)) {
          for (final persian in [true, false]) {
            final text = '${m.format(persianDigits: persian)} '
                '${c.label(persian: persian)}';
            expect(AmountReader.read(text, currency: c), m, reason: text);
          }
          expect(AmountReader.read('$m', currency: c), m, reason: '$m');
          final api = m.toApiString();
          expect(AmountReader.read(api, currency: c), m, reason: api);
        }
      }
      for (final v in [1500, 15000, 150000, 1500000, 25000000, 3200000000]) {
        expect(read(AmountFormat.abbreviate(v)), '$v');
        expect(read(AmountFormat.abbreviate(v, persian: false), usd), '$v');
        expect(
          read(AmountFormat.compact(v * 1000, language: WordsLanguage.fa)),
          '${v * 1000}',
        );
      }
    });
  });

  test('what the README promises', () {
    expectAll({
      'two and a half million': '2500000',
      'twelve dollars and five cents': '12.05',
      '1.5m': '1500000',
      '500k': '500000',
      '2bn': '2000000000',
      '3 lakh': '300000',
      r'$1,234.56': '1234.56',
      '1 234 567': '1234567',
      '100 (one hundred) dollars': '100',
      'half a million': '500000',
      '12.500': null,
    }, usd);
    expect(readings('1.234,56 €', usd), ['1,234.56 EUR']);
    expect(readings('12.500', usd), ['12.50 USD', '12,500.00 USD']);
    expectAll({
      'دو میلیون و نیم': '2500000',
      'نیم میلیون': '500000',
      '۲٫۵ میلیون': '2500000',
      '۵۰۰ هزار تومن': '500000',
      'صدوپنجاه\u200cهزار': '150000',
      'پونصد هزار': '500000',
      '۲/۵۰۰/۰۰۰': '2500000',
      '۲۵۰.۰۰۰': '250000',
      '25,000,000 ریال': '2500000',
      '۲۵٬۰۰۰٬۰۰۰ ریال': '2500000',
      '۲٬۵۰۰٬۰۰۰ (دو میلیون و پانصد هزار) تومان': '2500000',
      'half a million': '500000',
      'دو میلیون و پانصد': null,
    });
    expect(readings('دو میلیون و پانصد'), ['2,500,000 IRT', '2,000,500 IRT']);
  });

  test('never throws, whatever the text', () {
    final random = Random(7);
    const bits = [
      'دو', 'صد', 'هزار', 'میلیون', 'میلیارد', 'و', 'نیم', 'تومان', 'ریال', //
      'two', 'hundred', 'thousand', 'million', 'and', 'a', 'half', 'dollars',
      'cents', 'k', 'm', r'$', '€', '-', '+', '(', ')', '=', '/', '.', ',',
      '٫', '٬', '5', '12', '500', '000', '1,250', '1.250', ' ', ' ', ' ',
      'درهم', 'دینار', 'معادل', '\u200c', '\u200f', '🪙', '%', '0', '',
    ];
    for (var n = 0; n < 60000; n++) {
      final text = [
        for (var k = random.nextInt(9); k >= 0; k--)
          bits[random.nextInt(bits.length)],
      ].join(random.nextBool() ? ' ' : '');
      final c = Currency.common[random.nextInt(Currency.common.length)];
      final all = AmountReader.readings(text, fallback: c);
      expect(all.length, lessThanOrEqualTo(4), reason: text);
      expect(all.toSet().length, all.length, reason: text);
    }
  });
}
