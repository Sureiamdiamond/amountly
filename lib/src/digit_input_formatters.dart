import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'digits.dart';

/// Turns every Persian or Arabic-Indic digit the user types into a Latin
/// digit. Use it for fields whose text goes straight to an API (phone number,
/// national id, OTP code...).
class LatinDigitsInputFormatter extends TextInputFormatter {
  /// Creates a [LatinDigitsInputFormatter].
  const LatinDigitsInputFormatter({this.separators = false});

  /// Also convert `٫` `٬` `،` to `.` `,` `,`. Off by default so free-text
  /// fields (addresses...) keep their punctuation; turn it on for amounts.
  final bool separators;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = Digits.toLatin(newValue.text, separators: separators);
    return text == newValue.text ? newValue : newValue.copyWith(text: text);
  }
}

/// Shows every digit the user types as a Persian digit (۰-۹), so the field
/// looks Persian whatever keyboard is used. Read the value with
/// [LatinText.latinText] to send it to a server.
class PersianDigitsInputFormatter extends TextInputFormatter {
  /// Creates a [PersianDigitsInputFormatter].
  const PersianDigitsInputFormatter({this.separators = false});

  /// Also convert `.` `,` to `٫` `٬`.
  final bool separators;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = Digits.toPersian(newValue.text, separators: separators);
    return text == newValue.text ? newValue : newValue.copyWith(text: text);
  }
}

/// Reads a [TextEditingController]'s text with Latin digits.
///
/// Show Persian digits in the field, send Latin digits to the API:
///
/// ```dart
/// TextField(
///   controller: phone,
///   inputFormatters: const [PersianDigitsInputFormatter()],
/// );
/// api.send(phone.latinText);   // "09123456789"
/// ```
extension LatinText on TextEditingController {
  /// [TextEditingController.text] with Persian and Arabic-Indic digits
  /// converted to Latin ones.
  String get latinText => Digits.toLatin(text);
}
