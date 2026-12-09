import 'money.dart';

/// Ready-made validators for the `validator` of a money field or form.
///
/// Each one returns a function that gives `null` when the value is fine and the
/// message otherwise, so they plug straight in and can be combined with
/// [MoneyValidators.all]:
///
/// ```dart
/// MoneyWordsField(
///   validator: MoneyValidators.all([
///     MoneyValidators.multipleOf(1000, 'Use a multiple of 1,000'),
///     MoneyValidators.range(
///       Money(10000, Currency.irt), Money(5000000, Currency.irt),
///       'Between 10,000 and 5,000,000'),
///   ]),
/// )
/// ```
///
/// Limits must be in the same currency as the value; a value in another
/// currency is skipped (convert first if you need that).
abstract final class MoneyValidators {
  /// Fails when the field is empty.
  static String? Function(Money?) required(String message) =>
      (value) => value == null ? message : null;

  /// Fails when the value is below [limit].
  static String? Function(Money?) min(Money limit, String message) =>
      (value) => _comparable(value, limit) && value! < limit ? message : null;

  /// Fails when the value is above [limit].
  static String? Function(Money?) max(Money limit, String message) =>
      (value) => _comparable(value, limit) && value! > limit ? message : null;

  /// Fails when the value is outside `[low, high]`.
  static String? Function(Money?) range(
    Money low,
    Money high,
    String message,
  ) =>
      (value) => _comparable(value, low) && (value! < low || value > high)
          ? message
          : null;

  /// Fails when the value in minor units is not a multiple of [step].
  ///
  /// `multipleOf(1000, ...)` on Toman (no decimals) accepts 1,000 / 2,000 ...
  static String? Function(Money?) multipleOf(int step, String message) {
    if (step <= 0) throw ArgumentError.value(step, 'step', 'must be positive');
    final stepBig = BigInt.from(step);
    return (value) => value != null && value.minorBig % stepBig != BigInt.zero
        ? message
        : null;
  }

  /// Fails when the value is zero or negative.
  static String? Function(Money?) positive(String message) => (value) =>
      value != null && (value.isZero || value.isNegative) ? message : null;

  /// Runs [validators] in order and returns the first message.
  static String? Function(Money?) all(
    Iterable<String? Function(Money?)> validators,
  ) {
    final list = List.of(validators);
    return (value) {
      for (final v in list) {
        final message = v(value);
        if (message != null) return message;
      }
      return null;
    };
  }

  static bool _comparable(Money? value, Money limit) =>
      value != null && value.currency == limit.currency;
}
