import 'amount_format.dart';
import 'currency.dart';

/// An amount of money: a whole number of minor units plus a [Currency].
///
/// No floating point is involved, so `0.1 + 0.2` problems cannot happen.
///
/// ```dart
/// const Money(1234, Currency.usd);          // $12.34
/// Money.fromMajor(12.34, Currency.usd);     // the same
/// ```
class Money {
  /// Creates money from [minor] units (cents, fils...).
  const Money(this.minor, this.currency);

  /// Creates money from a major-unit number such as `12.34`.
  ///
  /// The value is rounded to the currency's decimals.
  factory Money.fromMajor(num amount, Currency currency) =>
      Money((amount * currency.minorFactor).round(), currency);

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
