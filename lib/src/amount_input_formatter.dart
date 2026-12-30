import 'package:flutter/services.dart';

import 'amount_format.dart';

/// A [TextInputFormatter] that groups digits by three, keeps a decimal part
/// (when [decimals] > 0), optionally shows Persian digits and keeps the caret
/// next to the digit it was on.
///
/// It accepts Latin, Persian and Arabic-Indic digits from any keyboard and
/// silently drops every other character. `.`, `/` and `٫` all work as a
/// decimal point.
class AmountInputFormatter extends TextInputFormatter {
  /// Creates an [AmountInputFormatter].
  const AmountInputFormatter({
    this.maxDigits = AmountFormat.defaultMaxDigits,
    this.decimals = 0,
    this.persianDigits = false,
    this.thousandsSeparator = ',',
    this.decimalSeparator = '.',
    this.allowNegative = false,
  }) : assert(maxDigits > 0);

  /// Whether a minus sign may come first, for amounts such as debts.
  final bool allowNegative;

  /// Maximum number of integer digits accepted.
  final int maxDigits;

  /// Maximum digits after the decimal point (0 = whole numbers only).
  final int decimals;

  /// Whether to display Persian digits (۰-۹).
  final bool persianDigits;

  /// The thousands separator. Must be a single character.
  final String thousandsSeparator;

  /// The decimal separator. Must be a single character.
  final String decimalSeparator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var text = newValue.text;
    var caret = newValue.selection.baseOffset;
    // A minus sign is kept apart and put back in front, when it leads.
    final dash = text.indexOf('-');
    final negative =
        allowNegative && dash >= 0 && text.substring(0, dash).trim().isEmpty;
    if (negative) {
      text = text.substring(0, dash) + text.substring(dash + 1);
      if (caret > dash) caret -= 1;
    }
    final result = AmountFormat.edit(
      text,
      caret,
      maxDigits: maxDigits,
      decimals: decimals,
      persianDigits: persianDigits,
      thousandsSeparator: thousandsSeparator,
      decimalSeparator: decimalSeparator,
    );
    final sign = negative ? '-' : '';
    return TextEditingValue(
      text: sign + result.text,
      selection: TextSelection.collapsed(offset: sign.length + result.cursor),
    );
  }
}
