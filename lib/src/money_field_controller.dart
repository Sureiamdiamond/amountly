import 'package:flutter/foundation.dart';

import 'currency.dart';
import 'money.dart';

/// Holds the amount and the currency of a [MoneyWordsField].
///
/// The amount is kept in **minor units** (cents, fils...), so there are no
/// floating-point errors.
///
/// ```dart
/// final controller = MoneyFieldController(currency: Currency.usd);
/// controller.money = Currency.usd.of(12.34);
/// controller.minor;   // 1234
/// controller.money;   // Money(1234, USD)
/// ```
class MoneyFieldController extends ChangeNotifier {
  /// Creates a controller. Give an initial [value], or just a [currency].
  ///
  /// [exchangeRate] is used when the user switches currency; see
  /// [convertMinor] for what happens without it.
  MoneyFieldController({Money? value, Currency? currency, this.exchangeRate})
      : assert(
          value == null || currency == null || value.currency == currency,
          'value and currency must agree',
        ),
        assert(
          value == null || !value.isNegative,
          'value must not be negative',
        ),
        _currency = value?.currency ?? currency ?? Currency.usd,
        _minor = value?.minorBig;

  /// Supplies live rates for currency switches and min/max limits.
  ExchangeRate? exchangeRate;

  BigInt? _minor;
  Currency _currency;

  /// The amount in minor units as a [BigInt] (exact on every platform and for
  /// any size), or `null` when the field is empty.
  BigInt? get minorBig => _minor;
  set minorBig(BigInt? newValue) {
    assert(
      newValue == null || !newValue.isNegative,
      'value must not be negative',
    );
    if (newValue == _minor) return;
    _minor = newValue;
    notifyListeners();
  }

  /// The amount in minor units as an `int`, or `null` when the field is empty.
  ///
  /// Throws [StateError] if the amount is beyond 2^53 - 1 (an `int` is not
  /// exact beyond that on the web); read [minorBig] for large amounts.
  int? get minor => money?.minor;
  set minor(int? newValue) =>
      minorBig = newValue == null ? null : BigInt.from(newValue);

  /// The selected currency.
  Currency get currency => _currency;

  /// Switches the currency and converts the amount (see [convertMinor]).
  set currency(Currency newCurrency) {
    if (newCurrency == _currency) return;
    final current = _minor;
    if (current != null) {
      _minor = convertMinorBig(
        current,
        _currency,
        newCurrency,
        rate: exchangeRate,
      );
    }
    _currency = newCurrency;
    notifyListeners();
  }

  /// The amount as [Money], or `null` when empty.
  Money? get money {
    final m = _minor;
    return m == null ? null : Money.fromBigInt(m, _currency);
  }

  /// The amount as plain text for an API call: Latin digits, `.` decimal point,
  /// no separators (`"1250000"`, `"12.34"`). `null` when the field is empty.
  ///
  /// The field may show Persian digits and thousands separators; this value
  /// never does. See [Money.toApiString].
  String? get apiValue => money?.toApiString();

  /// The amount as a JSON-friendly map with Latin digits, or `null` when
  /// empty. See [Money.toJson].
  Map<String, Object>? toJson() => money?.toJson();

  /// Sets the amount and the currency together, without converting.
  set money(Money? value) {
    assert(
      value == null || !value.isNegative,
      'value must not be negative',
    );
    final newCurrency = value?.currency ?? _currency;
    if (value?.minorBig == _minor && newCurrency == _currency) return;
    _minor = value?.minorBig;
    _currency = newCurrency;
    notifyListeners();
  }

  /// Adds [minorAmount] to the value (starting from 0 if empty).
  ///
  /// If [maxMinor] is given the result is clamped to it.
  void add(int minorAmount, {int? maxMinor}) => addBig(
        BigInt.from(minorAmount),
        maxMinor: maxMinor == null ? null : BigInt.from(maxMinor),
      );

  /// Like [add] but with [BigInt]s, for amounts beyond 2^53 - 1.
  void addBig(BigInt minorAmount, {BigInt? maxMinor}) {
    var next = (_minor ?? BigInt.zero) + minorAmount;
    if (maxMinor != null && next > maxMinor) next = maxMinor;
    minorBig = next;
  }

  /// Empties the field.
  void clear() => minor = null;
}
