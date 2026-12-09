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
  }) : assert(maxDigits > 0);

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
    final result = AmountFormat.edit(
      newValue.text,
      newValue.selection.baseOffset,
      maxDigits: maxDigits,
      decimals: decimals,
      persianDigits: persianDigits,
      thousandsSeparator: thousandsSeparator,
      decimalSeparator: decimalSeparator,
    );
    return TextEditingValue(
      text: result.text,
      selection: TextSelection.collapsed(offset: result.cursor),
    );
  }
}
