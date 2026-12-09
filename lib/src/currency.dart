/// A currency: its code, symbol, decimals and the words used to spell it.
///
/// Amounts are stored as whole numbers of the **minor unit** (cents, pence,
/// fils...). `decimals` says how many digits the minor unit takes, so 12.34 USD
/// is `1234` minor units and 5,000 IRT is `5000`.
///
/// Use one of the built-in constants such as [Currency.usd] or [Currency.irt],
/// look one up with [Currency.byCode], or define your own.
class Currency {
  /// Creates a currency.
  const Currency({
    required this.code,
    required this.symbol,
    required this.nameFa,
    required this.nameEn,
    required this.unitFa,
    required this.unitEn,
    required this.unitPluralEn,
    this.decimals = 2,
    this.minorFa = '',
    this.minorEn = '',
    this.minorPluralEn = '',
    this.quickAmounts = const <int>[10, 50, 100],
  }) : assert(decimals >= 0 && decimals <= 4);

  /// ISO 4217 code, e.g. `USD`. Toman uses `IRT`, which is not an ISO code but
  /// is widely used in Iran.
  final String code;

  /// The symbol, e.g. `$`.
  final String symbol;

  /// Display name in Persian, e.g. `دلار آمریکا`.
  final String nameFa;

  /// Display name in English, e.g. `US dollar`.
  final String nameEn;

  /// The unit as spelled in Persian amounts, e.g. `دلار`.
  final String unitFa;

  /// The unit as spelled in English amounts (singular), e.g. `dollar`.
  final String unitEn;

  /// The unit as spelled in English amounts (plural), e.g. `dollars`.
  final String unitPluralEn;

  /// Digits of the minor unit (2 for cents, 0 for yen, 3 for fils).
  final int decimals;

  /// Minor unit in Persian, e.g. `سنت`. Empty if [decimals] is 0.
  final String minorFa;

  /// Minor unit in English (singular), e.g. `cent`.
  final String minorEn;

  /// Minor unit in English (plural), e.g. `cents`.
  final String minorPluralEn;

  /// Default quick-add chip amounts, in **major** units.
  final List<int> quickAmounts;

  /// How many minor units make one major unit (100 for USD, 1 for JPY).
  int get minorFactor {
    var f = 1;
    for (var i = 0; i < decimals; i++) {
      f *= 10;
    }
    return f;
  }

  /// A short label for the unit: the Persian unit for `fa`, the code otherwise.
  String label({required bool persian}) => persian ? unitFa : code;

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Currency($code)';

  // ---------------------------------------------------------------------------
  // Built-in currencies
  // ---------------------------------------------------------------------------

  /// Iranian Toman (تومان). 1 Toman = 10 Rial.
  static const Currency irt = Currency(
    code: 'IRT',
    symbol: 'تومان',
    nameFa: 'تومان ایران',
    nameEn: 'Iranian toman',
    unitFa: 'تومان',
    unitEn: 'toman',
    unitPluralEn: 'tomans',
    decimals: 0,
    quickAmounts: <int>[100000, 500000, 1000000],
  );

  /// Iranian Rial (ریال).
  static const Currency irr = Currency(
    code: 'IRR',
    symbol: 'ریال',
    nameFa: 'ریال ایران',
    nameEn: 'Iranian rial',
    unitFa: 'ریال',
    unitEn: 'rial',
    unitPluralEn: 'rials',
    decimals: 0,
    quickAmounts: <int>[1000000, 5000000, 10000000],
  );

  /// United States dollar.
  static const Currency usd = Currency(
    code: 'USD',
    symbol: r'$',
    nameFa: 'دلار آمریکا',
    nameEn: 'US dollar',
    unitFa: 'دلار',
    unitEn: 'dollar',
    unitPluralEn: 'dollars',
    minorFa: 'سنت',
    minorEn: 'cent',
    minorPluralEn: 'cents',
  );

  /// Euro.
  static const Currency eur = Currency(
    code: 'EUR',
    symbol: '€',
    nameFa: 'یورو',
    nameEn: 'Euro',
    unitFa: 'یورو',
    unitEn: 'euro',
    unitPluralEn: 'euros',
    minorFa: 'سنت',
    minorEn: 'cent',
    minorPluralEn: 'cents',
  );

  /// British pound sterling.
  static const Currency gbp = Currency(
    code: 'GBP',
    symbol: '£',
    nameFa: 'پوند انگلیس',
    nameEn: 'British pound',
    unitFa: 'پوند',
    unitEn: 'pound',
    unitPluralEn: 'pounds',
    minorFa: 'پنس',
    minorEn: 'penny',
    minorPluralEn: 'pence',
  );

  /// United Arab Emirates dirham.
  static const Currency aed = Currency(
    code: 'AED',
    symbol: 'د.إ',
    nameFa: 'درهم امارات',
    nameEn: 'UAE dirham',
    unitFa: 'درهم',
    unitEn: 'dirham',
    unitPluralEn: 'dirhams',
    minorFa: 'فلس',
    minorEn: 'fils',
    minorPluralEn: 'fils',
  );

  /// Turkish lira.
  static const Currency tryLira = Currency(
    code: 'TRY',
    symbol: '₺',
    nameFa: 'لیر ترکیه',
    nameEn: 'Turkish lira',
    unitFa: 'لیر',
    unitEn: 'lira',
    unitPluralEn: 'liras',
    minorFa: 'کوروش',
    minorEn: 'kuruş',
    minorPluralEn: 'kuruş',
    quickAmounts: <int>[100, 500, 1000],
  );

  /// Canadian dollar.
  static const Currency cad = Currency(
    code: 'CAD',
    symbol: r'CA$',
    nameFa: 'دلار کانادا',
    nameEn: 'Canadian dollar',
    unitFa: 'دلار کانادا',
    unitEn: 'Canadian dollar',
    unitPluralEn: 'Canadian dollars',
    minorFa: 'سنت',
    minorEn: 'cent',
    minorPluralEn: 'cents',
  );

  /// Australian dollar.
  static const Currency aud = Currency(
    code: 'AUD',
    symbol: r'A$',
    nameFa: 'دلار استرالیا',
    nameEn: 'Australian dollar',
    unitFa: 'دلار استرالیا',
    unitEn: 'Australian dollar',
    unitPluralEn: 'Australian dollars',
    minorFa: 'سنت',
    minorEn: 'cent',
    minorPluralEn: 'cents',
  );

  /// Swiss franc.
  static const Currency chf = Currency(
    code: 'CHF',
    symbol: 'CHF',
    nameFa: 'فرانک سوئیس',
    nameEn: 'Swiss franc',
    unitFa: 'فرانک',
    unitEn: 'franc',
    unitPluralEn: 'francs',
    minorFa: 'راپن',
    minorEn: 'rappen',
    minorPluralEn: 'rappen',
  );

  /// Japanese yen.
  static const Currency jpy = Currency(
    code: 'JPY',
    symbol: '¥',
    nameFa: 'ین ژاپن',
    nameEn: 'Japanese yen',
    unitFa: 'ین',
    unitEn: 'yen',
    unitPluralEn: 'yen',
    decimals: 0,
    quickAmounts: <int>[1000, 5000, 10000],
  );

  /// Chinese yuan renminbi.
  static const Currency cny = Currency(
    code: 'CNY',
    symbol: 'CN¥',
    nameFa: 'یوان چین',
    nameEn: 'Chinese yuan',
    unitFa: 'یوان',
    unitEn: 'yuan',
    unitPluralEn: 'yuan',
    minorFa: 'فن',
    minorEn: 'fen',
    minorPluralEn: 'fen',
    quickAmounts: <int>[100, 500, 1000],
  );

  /// Indian rupee.
  static const Currency inr = Currency(
    code: 'INR',
    symbol: '₹',
    nameFa: 'روپیه هند',
    nameEn: 'Indian rupee',
    unitFa: 'روپیه',
    unitEn: 'rupee',
    unitPluralEn: 'rupees',
    minorFa: 'پیسه',
    minorEn: 'paisa',
    minorPluralEn: 'paise',
    quickAmounts: <int>[100, 500, 1000],
  );

  /// Saudi riyal.
  static const Currency sar = Currency(
    code: 'SAR',
    symbol: 'ر.س',
    nameFa: 'ریال عربستان',
    nameEn: 'Saudi riyal',
    unitFa: 'ریال سعودی',
    unitEn: 'Saudi riyal',
    unitPluralEn: 'Saudi riyals',
    minorFa: 'هللا',
    minorEn: 'halala',
    minorPluralEn: 'halalas',
  );

  /// Qatari riyal.
  static const Currency qar = Currency(
    code: 'QAR',
    symbol: 'ر.ق',
    nameFa: 'ریال قطر',
    nameEn: 'Qatari riyal',
    unitFa: 'ریال قطر',
    unitEn: 'Qatari riyal',
    unitPluralEn: 'Qatari riyals',
    minorFa: 'درهم',
    minorEn: 'dirham',
    minorPluralEn: 'dirhams',
  );

  /// Kuwaiti dinar (3 decimals).
  static const Currency kwd = Currency(
    code: 'KWD',
    symbol: 'KD',
    nameFa: 'دینار کویت',
    nameEn: 'Kuwaiti dinar',
    unitFa: 'دینار کویت',
    unitEn: 'Kuwaiti dinar',
    unitPluralEn: 'Kuwaiti dinars',
    decimals: 3,
    minorFa: 'فلس',
    minorEn: 'fils',
    minorPluralEn: 'fils',
    quickAmounts: <int>[5, 10, 50],
  );

  /// Iraqi dinar.
  static const Currency iqd = Currency(
    code: 'IQD',
    symbol: 'ع.د',
    nameFa: 'دینار عراق',
    nameEn: 'Iraqi dinar',
    unitFa: 'دینار عراق',
    unitEn: 'Iraqi dinar',
    unitPluralEn: 'Iraqi dinars',
    decimals: 0,
    quickAmounts: <int>[10000, 50000, 100000],
  );

  /// Russian ruble.
  static const Currency rub = Currency(
    code: 'RUB',
    symbol: '₽',
    nameFa: 'روبل روسیه',
    nameEn: 'Russian ruble',
    unitFa: 'روبل',
    unitEn: 'ruble',
    unitPluralEn: 'rubles',
    minorFa: 'کوپک',
    minorEn: 'kopeck',
    minorPluralEn: 'kopecks',
    quickAmounts: <int>[100, 500, 1000],
  );

  /// Afghan afghani.
  static const Currency afn = Currency(
    code: 'AFN',
    symbol: '؋',
    nameFa: 'افغانی',
    nameEn: 'Afghan afghani',
    unitFa: 'افغانی',
    unitEn: 'afghani',
    unitPluralEn: 'afghanis',
    minorFa: 'پول',
    minorEn: 'pul',
    minorPluralEn: 'puls',
    quickAmounts: <int>[100, 500, 1000],
  );

  /// Pakistani rupee.
  static const Currency pkr = Currency(
    code: 'PKR',
    symbol: 'Rs',
    nameFa: 'روپیه پاکستان',
    nameEn: 'Pakistani rupee',
    unitFa: 'روپیه پاکستان',
    unitEn: 'Pakistani rupee',
    unitPluralEn: 'Pakistani rupees',
    minorFa: 'پیسه',
    minorEn: 'paisa',
    minorPluralEn: 'paise',
    quickAmounts: <int>[1000, 5000, 10000],
  );

  /// Brazilian real.
  static const Currency brl = Currency(
    code: 'BRL',
    symbol: r'R$',
    nameFa: 'رئال برزیل',
    nameEn: 'Brazilian real',
    unitFa: 'رئال',
    unitEn: 'real',
    unitPluralEn: 'reais',
    minorFa: 'سنتاوو',
    minorEn: 'centavo',
    minorPluralEn: 'centavos',
  );

  /// South Korean won.
  static const Currency krw = Currency(
    code: 'KRW',
    symbol: '₩',
    nameFa: 'وون کره جنوبی',
    nameEn: 'South Korean won',
    unitFa: 'وون',
    unitEn: 'won',
    unitPluralEn: 'won',
    decimals: 0,
    quickAmounts: <int>[10000, 50000, 100000],
  );

  /// Swedish krona.
  static const Currency sek = Currency(
    code: 'SEK',
    symbol: 'kr',
    nameFa: 'کرون سوئد',
    nameEn: 'Swedish krona',
    unitFa: 'کرون',
    unitEn: 'krona',
    unitPluralEn: 'kronor',
    minorFa: 'اوره',
    minorEn: 'öre',
    minorPluralEn: 'öre',
    quickAmounts: <int>[100, 500, 1000],
  );

  /// All built-in currencies, most commonly used first.
  static const List<Currency> common = <Currency>[
    usd,
    eur,
    gbp,
    irt,
    irr,
    aed,
    tryLira,
    cad,
    aud,
    chf,
    jpy,
    cny,
    inr,
    sar,
    qar,
    kwd,
    iqd,
    rub,
    afn,
    pkr,
    brl,
    krw,
    sek,
  ];

  /// Finds a built-in currency by its code (case-insensitive), or `null`.
  static Currency? byCode(String code) {
    final upper = code.toUpperCase();
    for (final c in common) {
      if (c.code == upper) return c;
    }
    return null;
  }
}

/// Returns how many units of [to] one unit of [from] is worth, or `null` when
/// unknown. Supply your own live rates through this callback.
typedef ExchangeRate = double? Function(Currency from, Currency to);

/// Whether an amount can be converted between [from] and [to].
///
/// Same currency and the Toman ⇄ Rial pair always can. Anything else needs
/// [rate] to return a value.
bool canConvert(Currency from, Currency to, {ExchangeRate? rate}) {
  if (from == to) return true;
  if (_isIranianPair(from, to)) return true;
  return rate?.call(from, to) != null;
}

bool _isIranianPair(Currency a, Currency b) =>
    (a == Currency.irt && b == Currency.irr) ||
    (a == Currency.irr && b == Currency.irt);

/// Converts [minor] units of [from] to minor units of [to].
///
/// * same currency: unchanged
/// * Toman ⇄ Rial: exact (1 Toman = 10 Rial; Rial → Toman rounds down)
/// * otherwise: uses [rate]; if no rate is known the **numeric amount is kept**
///   (100 USD becomes 100 EUR) and only the decimals are re-scaled.
///
/// Use [convertMinorBig] for amounts beyond 2^53 - 1.
int convertMinor(int minor, Currency from, Currency to, {ExchangeRate? rate}) =>
    convertMinorBig(BigInt.from(minor), from, to, rate: rate).toInt();

/// Like [convertMinor] but with [BigInt]s: exact for any size on every
/// platform. Rates are applied with 15 decimal digits of precision.
BigInt convertMinorBig(
  BigInt minor,
  Currency from,
  Currency to, {
  ExchangeRate? rate,
}) {
  if (from == to) return minor;
  if (from == Currency.irt && to == Currency.irr) return minor * _ten;
  if (from == Currency.irr && to == Currency.irt) return minor ~/ _ten;
  final r = rate?.call(from, to) ?? 1.0;
  final scale = BigInt.from(1000000000000000); // 1e15
  final scaledRate = BigInt.from((r * 1e15).roundToDouble());
  final numerator = minor.abs() * scaledRate * BigInt.from(to.minorFactor);
  final denominator = BigInt.from(from.minorFactor) * scale;
  // Round half away from zero, like num.round().
  final rounded =
      (numerator * BigInt.two + denominator) ~/ (denominator * BigInt.two);
  return minor.isNegative ? -rounded : rounded;
}

final BigInt _ten = BigInt.from(10);
