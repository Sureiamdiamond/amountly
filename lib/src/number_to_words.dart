import 'currency.dart';
import 'money.dart';
import 'words_language.dart';

const _faOnes = <String>[
  'صفر',
  'یک',
  'دو',
  'سه',
  'چهار',
  'پنج',
  'شش',
  'هفت',
  'هشت',
  'نه',
  'ده',
  'یازده',
  'دوازده',
  'سیزده',
  'چهارده',
  'پانزده',
  'شانزده',
  'هفده',
  'هجده',
  'نوزده',
];
const _faTens = <String>[
  '',
  '',
  'بیست',
  'سی',
  'چهل',
  'پنجاه',
  'شصت',
  'هفتاد',
  'هشتاد',
  'نود',
];
const _faHundreds = <String>[
  '',
  'صد',
  'دویست',
  'سیصد',
  'چهارصد',
  'پانصد',
  'ششصد',
  'هفتصد',
  'هشتصد',
  'نهصد',
];
const _faScales = <String>[
  '',
  'هزار',
  'میلیون',
  'میلیارد',
  'تریلیون',
  'کوادریلیون',
  'کوینتیلیون',
  'سکستیلیون',
  'سپتیلیون',
  'اکتیلیون',
  'نونیلیون',
  'دسیلیون',
];

const _enOnes = <String>[
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];
const _enTens = <String>[
  '',
  '',
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];
const _enScales = <String>[
  '',
  'thousand',
  'million',
  'billion',
  'trillion',
  'quadrillion',
  'quintillion',
  'sextillion',
  'septillion',
  'octillion',
  'nonillion',
  'decillion',
];

/// Converts whole numbers and money to words in Persian or English.
///
/// ```dart
/// NumberToWords.convert(1234567, language: WordsLanguage.en);
/// // one million two hundred thirty-four thousand five hundred sixty-seven
///
/// NumberToWords.money(Money(12345, Currency.usd), language: WordsLanguage.en);
/// // one hundred twenty-three dollars and forty-five cents
///
/// NumberToWords.money(Money(1500000, Currency.irt));
/// // یک میلیون و پانصد هزار تومان
/// ```
final class NumberToWords {
  NumberToWords._();

  /// The most digits a number can have to be spelled out (36, up to
  /// decillions).
  static const int maxDigits = 36;

  /// The largest absolute value that can be converted: 10^36 - 1.
  static final BigInt maxSupportedBig =
      BigInt.from(10).pow(maxDigits) - BigInt.one;

  /// The largest integer every platform (including the web) represents
  /// exactly: 2^53 - 1.
  @Deprecated('Words now work up to maxSupportedBig; use convertBig for '
      'numbers beyond this.')
  static const int maxSupported = 9007199254740991;

  /// Converts [value] to words.
  ///
  /// * [omitOneBeforeThousand] (Persian) writes 1,000 as `هزار` instead of
  ///   `یک هزار`.
  /// * [britishAnd] (English) writes `one hundred and five`.
  ///
  /// On the web an `int` is only exact up to 2^53 - 1; pass a [BigInt] to
  /// [convertBig] for anything larger.
  static String convert(
    int value, {
    WordsLanguage language = WordsLanguage.fa,
    bool omitOneBeforeThousand = true,
    bool britishAnd = false,
  }) =>
      convertBig(
        BigInt.from(value),
        language: language,
        omitOneBeforeThousand: omitOneBeforeThousand,
        britishAnd: britishAnd,
      );

  /// Like [convert] but for a [BigInt], with no platform limit.
  ///
  /// Throws [RangeError] if `value.abs()` exceeds [maxSupportedBig].
  static String convertBig(
    BigInt value, {
    WordsLanguage language = WordsLanguage.fa,
    bool omitOneBeforeThousand = true,
    bool britishAnd = false,
  }) {
    if (value.abs() > maxSupportedBig) {
      throw RangeError(
        'value $value must be between -$maxSupportedBig and $maxSupportedBig',
      );
    }
    final fa = language == WordsLanguage.fa;
    if (value == BigInt.zero) return fa ? _faOnes[0] : _enOnes[0];
    if (value.isNegative) {
      final rest = convertBig(
        -value,
        language: language,
        omitOneBeforeThousand: omitOneBeforeThousand,
        britishAnd: britishAnd,
      );
      return fa ? 'منفی $rest' : 'minus $rest';
    }
    return fa
        ? _persian(value, omitOneBeforeThousand)
        : _english(value, britishAnd);
  }

  /// Spells [money] out, including the currency and its minor unit.
  ///
  /// `12.34 USD` → `twelve dollars and thirty-four cents`.
  ///
  /// With [chequeStyle] the words are closed like on a bank cheque, so nothing
  /// can be added: «فقط صد هزار تومان» / `twelve dollars only`.
  static String money(
    Money money, {
    WordsLanguage language = WordsLanguage.fa,
    bool omitOneBeforeThousand = true,
    bool britishAnd = false,
    bool chequeStyle = false,
  }) {
    final fa = language == WordsLanguage.fa;
    final c = money.currency;
    final abs = money.minorBig.abs();
    final factor = BigInt.from(c.minorFactor);
    final major = abs ~/ factor;
    final frac = (abs % factor).toInt();

    String words(Object n) => convertBig(
          n is BigInt ? n : BigInt.from(n as int),
          language: language,
          omitOneBeforeThousand: omitOneBeforeThousand,
          britishAnd: britishAnd,
        );

    final parts = <String>[];
    if (major > BigInt.zero || frac == 0) {
      final unit =
          fa ? c.unitFa : (major == BigInt.one ? c.unitEn : c.unitPluralEn);
      parts.add('${words(major)} $unit');
    }
    if (frac > 0) {
      final unit = fa ? c.minorFa : (frac == 1 ? c.minorEn : c.minorPluralEn);
      parts.add('${words(frac)} $unit');
    }
    final text = parts.join(fa ? ' و ' : ' and ');
    final signed =
        money.isNegative ? (fa ? 'منفی $text' : 'minus $text') : text;
    if (!chequeStyle) return signed;
    return fa ? 'فقط $signed' : '$signed only';
  }

  // ---------------------------------------------------------------- Persian

  static String _persian(BigInt value, bool omitOneBeforeThousand) {
    final groups = _groups(value);
    final parts = <String>[];
    for (var i = groups.length - 1; i >= 0; i--) {
      final g = groups[i];
      if (g == 0) continue;
      final leadingThousand =
          i == 1 && g == 1 && groups.length == 2 && omitOneBeforeThousand;
      if (leadingThousand) {
        parts.add(_faScales[1]);
        continue;
      }
      final words = _faThree(g);
      parts.add(i == 0 ? words : '$words ${_faScales[i]}');
    }
    return parts.join(' و ');
  }

  static String _faThree(int n) {
    final parts = <String>[];
    final h = n ~/ 100;
    final r = n % 100;
    if (h > 0) parts.add(_faHundreds[h]);
    if (r > 0) {
      if (r < 20) {
        parts.add(_faOnes[r]);
      } else {
        parts.add(_faTens[r ~/ 10]);
        if (r % 10 > 0) parts.add(_faOnes[r % 10]);
      }
    }
    return parts.join(' و ');
  }

  // ---------------------------------------------------------------- English

  static String _english(BigInt value, bool britishAnd) {
    final groups = _groups(value);
    final parts = <String>[];
    for (var i = groups.length - 1; i >= 0; i--) {
      final g = groups[i];
      if (g == 0) continue;
      final words = _enThree(g, britishAnd);
      parts.add(i == 0 ? words : '$words ${_enScales[i]}');
    }
    // British: "one thousand and five".
    if (britishAnd && groups.length > 1 && groups[0] > 0 && groups[0] < 100) {
      parts.insert(parts.length - 1, 'and');
    }
    return parts.join(' ');
  }

  static String _enThree(int n, bool britishAnd) {
    final parts = <String>[];
    final h = n ~/ 100;
    final r = n % 100;
    if (h > 0) parts.add('${_enOnes[h]} hundred');
    if (r > 0) {
      if (h > 0 && britishAnd) parts.add('and');
      if (r < 20) {
        parts.add(_enOnes[r]);
      } else {
        final unit = r % 10;
        parts.add(
          unit == 0 ? _enTens[r ~/ 10] : '${_enTens[r ~/ 10]}-${_enOnes[unit]}',
        );
      }
    }
    return parts.join(' ');
  }

  static List<int> _groups(BigInt value) {
    final groups = <int>[];
    final thousand = BigInt.from(1000);
    var rest = value;
    while (rest > BigInt.zero) {
      groups.add((rest % thousand).toInt());
      rest ~/= thousand;
    }
    return groups;
  }
}

/// Convenience: `money.toWords(language: WordsLanguage.en)`.
extension MoneyWords on Money {
  /// Spells this amount out. See [NumberToWords.money].
  String toWords({
    WordsLanguage language = WordsLanguage.fa,
    bool omitOneBeforeThousand = true,
    bool britishAnd = false,
  }) =>
      NumberToWords.money(
        this,
        language: language,
        omitOneBeforeThousand: omitOneBeforeThousand,
        britishAnd: britishAnd,
      );
}

/// Convenience: `Currency.usd.of(1234)` is `Money(1234, Currency.usd)`.
extension CurrencyMoney on Currency {
  /// Creates [Money] from whole **minor** units.
  Money ofMinor(int minor) => Money(minor, this);

  /// Creates [Money] from a [BigInt] number of minor units (no size limit).
  Money ofMinorBig(BigInt minor) => Money.fromBigInt(minor, this);

  /// Creates [Money] from a major-unit number such as `12.34`.
  Money of(num major) => Money.fromMajor(major, this);
}
