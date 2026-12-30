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
  ///
  /// On the web an `int` is only exact up to 2^53 - 1; for larger amounts use
  /// [Money.fromBigInt].
  const Money(int minor, this.currency)
      : _small = minor,
        _large = null;

  const Money._(this._small, this._large, this.currency);

  /// Creates money from a [BigInt] number of minor units. No size limit and
  /// exact on every platform.
  factory Money.fromBigInt(BigInt minor, Currency currency) {
    if (minor.abs() <= _safeMax) {
      return Money(minor.toInt(), currency);
    }
    return Money._(0, minor, currency);
  }

  /// Creates money from a major-unit number such as `12.34`.
  ///
  /// The value is rounded to the currency's decimals.
  factory Money.fromMajor(num amount, Currency currency) =>
      Money((amount * currency.minorFactor).round(), currency);

  /// Zero in [currency].
  factory Money.zero(Currency currency) => Money(0, currency);

  /// Largest `int` that every platform, including the web, holds exactly.
  static final BigInt _safeMax = BigInt.from(9007199254740991);

  // Amounts that fit in a JS-safe int live in _small; bigger ones in _large.
  final int _small;
  final BigInt? _large;

  /// The amount in minor units as a [BigInt]: exact on every platform and for
  /// any size. 12.34 USD → `BigInt.from(1234)`.
  BigInt get minorBig => _large ?? BigInt.from(_small);

  /// Minor units (cents, fils...) as an `int`. 12.34 USD → `1234`.
  ///
  /// Throws [StateError] when the amount is beyond 2^53 - 1, because an `int`
  /// cannot hold it exactly on the web. Use [minorBig] for such amounts.
  int get minor {
    if (_large != null) {
      throw StateError(
        'The amount $_large is too large for an int on every platform; '
        'use minorBig instead.',
      );
    }
    return _small;
  }

  /// `true` when [minor] can be read as an `int` on every platform.
  bool get fitsInt => _large == null;

  /// `true` when the amount is zero.
  bool get isZero => _large == null && _small == 0;

  /// `true` when the amount is below zero.
  bool get isNegative => minorBig.isNegative;

  /// The absolute value.
  Money abs() => Money.fromBigInt(minorBig.abs(), currency);

  /// Spells the amount out, e.g. `twelve dollars and thirty-four cents`.
  ///
  /// Shortcut for [NumberToWords.money]; handy outside the widget (receipts,
  /// PDFs, SMS).
  String toWords({
    WordsLanguage language = WordsLanguage.fa,
    bool omitOneBeforeThousand = true,
    bool britishAnd = false,
    bool chequeStyle = false,
  }) =>
      NumberToWords.money(
        this,
        language: language,
        omitOneBeforeThousand: omitOneBeforeThousand,
        britishAnd: britishAnd,
        chequeStyle: chequeStyle,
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
    return Money.fromBigInt(minorBig + other.minorBig, currency);
  }

  /// Subtracts [other]. Both must be in the same currency.
  Money operator -(Money other) {
    _sameCurrency(other);
    return Money.fromBigInt(minorBig - other.minorBig, currency);
  }

  /// Multiplies by a whole [factor].
  Money operator *(int factor) =>
      Money.fromBigInt(minorBig * BigInt.from(factor), currency);

  /// The negated amount.
  Money operator -() => Money.fromBigInt(-minorBig, currency);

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
    return minorBig.compareTo(other.minorBig);
  }

  /// The currency.
  final Currency currency;

  /// Whole major units, rounded toward zero, as a [BigInt].
  BigInt get majorBig => minorBig ~/ BigInt.from(currency.minorFactor);

  /// Whole major units, rounded toward zero. 12.34 USD → `12`.
  ///
  /// Throws [StateError] when it does not fit an `int` on every platform; use
  /// [majorBig] then.
  int get major {
    final m = majorBig;
    if (m.abs() > _safeMax) {
      throw StateError('The major amount $m is too large for an int; '
          'use majorBig instead.');
    }
    return m.toInt();
  }

  /// The remaining minor units. 12.34 USD → `34`.
  int get fraction =>
      (minorBig.abs() % BigInt.from(currency.minorFactor)).toInt();

  /// The amount as a `double`. Fine for display, not for arithmetic.
  double get asDouble => minorBig.toDouble() / currency.minorFactor;

  /// Formats the number (no currency label), e.g. `12,345.67`.
  String format({
    bool persianDigits = false,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
    bool trimZeros = false,
  }) =>
      AmountFormat.formatBig(
        minorBig,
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
  String toApiString({bool trimZeros = false}) => AmountFormat.formatBig(
        minorBig,
        decimals: currency.decimals,
        persianDigits: false,
        thousandsSeparator: '',
        decimalSeparator: '.',
        trimZeros: trimZeros,
      );

  /// A JSON-friendly map with Latin digits only:
  /// `{amount: "1234.50", minor: 123450, currency: "USD", decimals: 2}`.
  ///
  /// `minor` is an `int`, except for amounts beyond 2^53 - 1 where it is a
  /// string, so no digit is lost on the web.
  Map<String, Object> toJson() => {
        'amount': toApiString(),
        'minor': fitsInt ? _small : minorBig.toString(),
        'currency': currency.code,
        'decimals': currency.decimals,
      };

  /// Parses text typed in any digits (Latin, Persian or Arabic-Indic), with or
  /// without thousands separators, e.g. `"۱٬۲۳۴٫۵"`. Returns `null` when the
  /// text has no number.
  ///
  /// Only the digits count, which suits a stored value. For what people write
  /// («۲ میلیون», `$1.5m`) use `AmountReader.read`.
  static Money? tryParse(String text, Currency currency) {
    final minor = AmountFormat.parseMinorBig(
      text,
      decimals: currency.decimals,
    );
    return minor == null ? null : Money.fromBigInt(minor, currency);
  }

  /// Converts to [target] using [rate] (see [convertMinor] for the rules).
  Money convertTo(Currency target, {ExchangeRate? rate}) => Money.fromBigInt(
        convertMinorBig(minorBig, currency, target, rate: rate),
        target,
      );

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.currency == currency &&
      other.minorBig == minorBig;

  @override
  int get hashCode => Object.hash(minorBig, currency);

  @override
  String toString() => '${format()} ${currency.code}';
}

/// Adding up a list of amounts.
extension MoneyTotal on Iterable<Money> {
  /// The sum of these amounts, in [currency]. An empty list gives zero.
  ///
  /// Amounts in another currency are converted with [rate]; Toman and Rial
  /// need none. The amounts of each currency are added first, so a rounding
  /// happens once per currency. Without a rate for a currency this throws an
  /// [ArgumentError], like `+` does, instead of adding dollars to euros.
  ///
  /// ```dart
  /// final sum = [Money(1200, Currency.usd), Money(350, Currency.usd)]
  ///     .total(Currency.usd);       // $15.50
  /// sum.toWords();                  // پانزده دلار و پنجاه سنت
  /// ```
  Money total(Currency currency, {ExchangeRate? rate}) {
    final sums = <Currency, Money>{};
    for (final money in this) {
      final sum = sums[money.currency];
      sums[money.currency] = sum == null ? money : sum + money;
    }
    var result = Money.zero(currency);
    for (final sum in sums.values) {
      if (!canConvert(sum.currency, currency, rate: rate)) {
        throw ArgumentError(
          'No rate from ${sum.currency.code} to ${currency.code}.',
        );
      }
      result = result + sum.convertTo(currency, rate: rate);
    }
    return result;
  }
}
