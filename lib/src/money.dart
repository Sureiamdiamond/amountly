import 'amount_format.dart';
import 'currency.dart';
import 'number_to_words.dart';
import 'words_language.dart';

/// An amount of money: a whole number of minor units plus a [Currency].
///
/// No floating point is involved, so `0.1 + 0.2` problems cannot happen.
///
/// ```dart
/// const Money(1234, Currency.usd);          // $12.34
/// Money.fromMajor(12.34, Currency.usd);     // the same
/// ```
class Money implements Comparable<Money> {
  /// Creates money from [minor] units (cents, fils...).
  const Money(this.minor, this.currency);

  /// Creates money from a major-unit number such as `12.34`.
  ///
  /// The value is rounded to the currency's decimals.
  factory Money.fromMajor(num amount, Currency currency) =>
      Money((amount * currency.minorFactor).round(), currency);

  /// Zero in [currency].
  factory Money.zero(Currency currency) => Money(0, currency);

  /// `true` when the amount is zero.
  bool get isZero => minor == 0;

  /// `true` when the amount is below zero.
  bool get isNegative => minor < 0;

  /// The absolute value.
  Money abs() => Money(minor.abs(), currency);

  /// Spells the amount out, e.g. `twelve dollars and thirty-four cents`.
  ///
  /// Shortcut for [NumberToWords.money]; handy outside the widget (receipts,
  /// PDFs, SMS).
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

  void _sameCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError(
        'Currencies differ: ${currency.code} and ${other.currency.code}. '
        'Use convertTo first.',
      );
    }
  }

  /// Adds [other]. Both must be in the same currency.
  Money operator +(Money other) {
    _sameCurrency(other);
    return Money(minor + other.minor, currency);
  }

  /// Subtracts [other]. Both must be in the same currency.
  Money operator -(Money other) {
    _sameCurrency(other);
    return Money(minor - other.minor, currency);
  }

  /// Multiplies by a whole [factor].
  Money operator *(int factor) => Money(minor * factor, currency);

  /// The negated amount.
  Money operator -() => Money(-minor, currency);

  /// Whether this is smaller than [other] (same currency).
  bool operator <(Money other) => compareTo(other) < 0;

  /// Whether this is smaller than or equal to [other] (same currency).
  bool operator <=(Money other) => compareTo(other) <= 0;

  /// Whether this is larger than [other] (same currency).
  bool operator >(Money other) => compareTo(other) > 0;

  /// Whether this is larger than or equal to [other] (same currency).
  bool operator >=(Money other) => compareTo(other) >= 0;

  /// Compares with [other]; throws [ArgumentError] across currencies.
  @override
  int compareTo(Money other) {
    _sameCurrency(other);
    return minor.compareTo(other.minor);
  }

  /// Minor units (cents, fils...). 12.34 USD → `1234`.
  final int minor;

  /// The currency.
  final Currency currency;

  /// Whole major units, rounded toward zero. 12.34 USD → `12`.
  int get major => minor ~/ currency.minorFactor;

  /// The remaining minor units. 12.34 USD → `34`.
  int get fraction => minor.abs() % currency.minorFactor;

  /// The amount as a `double`. Fine for display, not for arithmetic.
  double get asDouble => minor / currency.minorFactor;

  /// Formats the number (no currency label), e.g. `12,345.67`.
  String format({
    bool persianDigits = false,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
    bool trimZeros = false,
  }) =>
      AmountFormat.format(
        minor,
        decimals: currency.decimals,
        persianDigits: persianDigits,
        thousandsSeparator: thousandsSeparator,
        decimalSeparator: decimalSeparator,
        trimZeros: trimZeros,
      );

  /// The amount as plain text for a backend: Latin digits, `.` as the
  /// decimal point and no thousands separator. `1234.5 USD` → `"1234.50"`,
  /// `1500000 Toman` → `"1500000"`.
  ///
  /// This never contains Persian digits, whatever the field displays. With
  /// [trimZeros] a trailing `.00` is dropped (`"1234.5"`).
  String toApiString({bool trimZeros = false}) => AmountFormat.format(
        minor,
        decimals: currency.decimals,
        persianDigits: false,
        thousandsSeparator: '',
        decimalSeparator: '.',
        trimZeros: trimZeros,
      );

  /// A JSON-friendly map with Latin digits only:
  /// `{amount: "1234.50", minor: 123450, currency: "USD", decimals: 2}`.
  Map<String, Object> toJson() => {
        'amount': toApiString(),
        'minor': minor,
        'currency': currency.code,
        'decimals': currency.decimals,
      };

  /// Parses text typed in any digits (Latin, Persian or Arabic-Indic), with or
  /// without thousands separators, e.g. `"۱٬۲۳۴٫۵"`. Returns `null` when the
  /// text has no number.
  static Money? tryParse(String text, Currency currency) {
    final minor = AmountFormat.parseMinor(text, decimals: currency.decimals);
    return minor == null ? null : Money(minor, currency);
  }

  /// Converts to [target] using [rate] (see [convertMinor] for the rules).
  Money convertTo(Currency target, {ExchangeRate? rate}) =>
      Money(convertMinor(minor, currency, target, rate: rate), target);

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => '${format()} ${currency.code}';
}
