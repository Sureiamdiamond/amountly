import 'money.dart';

/// Works out what someone is on the way to typing: `15` in a Toman field is
/// probably 15,000, 150,000 or 1,500,000.
///
/// `MoneyWordsField(showSuggestions: true)` shows these as chips. Use it
/// directly to put them under a field of your own:
///
/// ```dart
/// AmountSuggestions.of(const Money(15, Currency.irt));
/// // [15,000 IRT, 150,000 IRT, 1,500,000 IRT]
/// ```
abstract final class AmountSuggestions {
  /// The likely amounts that begin with the digits of [typed], smallest first
  /// and at most [count].
  ///
  /// What is likely follows from [quickAmounts], in major units (by default the
  /// currency's own): from a tenth of the smallest up to ten times the largest.
  /// For real estate pass amounts in billions and the suggestions follow.
  ///
  /// Amounts outside [min] and [max] are left out; both must be in the currency
  /// of [typed]. There is nothing to suggest for zero, for an amount with a
  /// fraction, or once [typed] has reached the usual size.
  static List<Money> of(
    Money typed, {
    List<int>? quickAmounts,
    Money? min,
    Money? max,
    int count = 3,
  }) {
    final currency = typed.currency;
    final usual = quickAmounts == null || quickAmounts.isEmpty
        ? currency.quickAmounts
        : quickAmounts;
    final major = typed.majorBig;
    if (usual.isEmpty || typed.fraction != 0 || major <= BigInt.zero) {
      return const [];
    }
    final smallest = usual.reduce((a, b) => a < b ? a : b);
    final largest = usual.reduce((a, b) => a > b ? a : b);
    if (major >= BigInt.from(largest)) return const [];

    final ten = BigInt.from(10);
    final low = BigInt.from(smallest) ~/ ten;
    final high = BigInt.from(largest) * ten;
    final found = <Money>[];
    for (var next = major * ten;
        next <= high && found.length < count;
        next *= ten) {
      if (next < low) continue;
      final money = Money.fromBigInt(
        next * BigInt.from(currency.minorFactor),
        currency,
      );
      if (min != null && money < min) continue;
      if (max != null && money > max) break;
      found.add(money);
    }
    return found;
  }
}
