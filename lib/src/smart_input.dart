// What MoneyWordsField(smartInput: true) and MoneyFieldController.readText
// share. Internal: not exported from amountly.dart.

import 'package:flutter/services.dart';

import 'amount_format.dart';
import 'amount_input_formatter.dart';
import 'amount_reader.dart';
import 'currency.dart';
import 'digits.dart';
import 'money.dart';

/// One way to understand a text: the amount to keep and, when that is a
/// conversion, the amount the text named.
typedef SmartReading = ({Money money, Money? from});

/// Everything [text] can mean in a field that holds [current].
///
/// Toman and Rial are converted to the one the field holds. Another currency
/// is switched to when it is [selectable], or else converted with [rate].
List<SmartReading> smartReadings(
  String text, {
  required Currency current,
  required Iterable<Currency> selectable,
  ExchangeRate? rate,
  int maxDigits = AmountFormat.maxDigitsLimit,
  String thousandsSeparator = ',',
  String decimalSeparator = '.',
  bool allowNegative = false,
}) {
  final readings = <SmartReading>[];
  for (final said in AmountReader.readings(
    text,
    fallback: current,
    currencies: selectable,
    thousandsSeparator: thousandsSeparator,
    decimalSeparator: decimalSeparator,
  )) {
    final SmartReading reading;
    if (said.currency == current ||
        (selectable.contains(said.currency) &&
            !canConvert(said.currency, current))) {
      reading = (money: said, from: null);
    } else if (canConvert(said.currency, current, rate: rate)) {
      reading = (money: said.convertTo(current, rate: rate), from: said);
    } else {
      continue;
    }
    final money = reading.money;
    if (money.isNegative && !allowNegative) continue;
    if (money.majorBig.toString().length > maxDigits) continue;
    readings.add(reading);
  }
  return readings;
}

/// Lets a money field take text: digits are grouped as you type by [plain],
/// anything else («دو میلیون», `1.5m`) is left the way it was typed.
class SmartAmountFormatter extends TextInputFormatter {
  /// Creates the formatter around [plain].
  const SmartAmountFormatter(this.plain, {required this.onEdit});

  /// Formats ordinary numbers.
  final AmountInputFormatter plain;

  /// Called before every edit, with whether it brings a whole amount at once
  /// (paste, autofill).
  final void Function({required bool pasted}) onEdit;

  /// Whether [text] is a number that [plain] would show just the same.
  bool isPlain(String signed) {
    final text = _unsigned(signed);
    final formatted = AmountFormat.edit(
      text,
      -1,
      maxDigits: plain.maxDigits,
      decimals: plain.decimals,
      persianDigits: false,
      thousandsSeparator: plain.thousandsSeparator,
      decimalSeparator: plain.decimalSeparator,
    ).text;
    final typed = Digits.toLatin(text, separators: false);
    return typed == formatted || '0$typed' == formatted; // ".5"
  }

  /// [text] without the leading minus sign that [plain] would keep.
  String _unsigned(String text) =>
      plain.allowNegative && text.startsWith('-') ? text.substring(1) : text;

  /// One digit more than the currency has decimals. On its own [plain] would
  /// drop it, but `12.500` and `1.234.567` start out this way.
  bool _overflows(String text) {
    final point = text.indexOf(plain.decimalSeparator);
    return point >= 0 &&
        AmountFormat.digitsOnly(text.substring(point)).length > plain.decimals;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    onEdit(pasted: false);
    final before = oldValue.text;
    final after = newValue.text;
    if (isPlain(after)) return plain.formatEditUpdate(oldValue, newValue);

    // What the two texts share at both ends was not touched by this edit.
    final shorter = before.length < after.length ? before.length : after.length;
    var start = 0;
    while (start < shorter && before[start] == after[start]) {
      start++;
    }
    var end = 0;
    while (end < shorter - start &&
        before[before.length - 1 - end] == after[after.length - 1 - end]) {
      end++;
    }
    final added = after.substring(start, after.length - end);
    final digitsAdded = AmountFormat.digitsOnly(added);
    if (digitsAdded.length == _unsigned(added).length &&
        isPlain(before) &&
        !_overflows(after)) {
      return plain.formatEditUpdate(oldValue, newValue);
    }

    final selected = oldValue.selection;
    final replacedAll = start + end == 0 ||
        (selected.isValid &&
            selected.start == 0 &&
            selected.end == before.length);
    if (replacedAll &&
        added.length > 1 &&
        digitsAdded.isNotEmpty &&
        newValue.composing.isCollapsed) {
      onEdit(pasted: true);
    }
    // One kind of digits, as in a plain number. Same length, so the caret and
    // the text the keyboard is still composing stay where they are.
    return newValue.copyWith(
      text: plain.persianDigits
          ? Digits.toPersian(after)
          : Digits.toLatin(after, separators: false),
    );
  }
}
