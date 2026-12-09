/// Converts digits between Latin (0-9), Persian (۰-۹) and Arabic-Indic (٠-٩).
///
/// Backends almost never understand Persian digits, so show Persian digits to
/// the user and send Latin digits to the server:
///
/// ```dart
/// Digits.toLatin('۱٬۲۵۰٫۵۰');   // 1,250.50
/// Digits.toPersian('1250.50');   // ۱۲۵۰.۵۰
/// '۱۲۳'.latinDigits;             // 123
/// ```
///
/// Pure Dart, no Flutter needed.
final class Digits {
  Digits._();

  static const int _latinZero = 0x30;
  static const int _persianZero = 0x06F0;
  static const int _arabicZero = 0x0660;

  /// Replaces every Persian (۰-۹) and Arabic-Indic (٠-٩) digit in [input]
  /// with its Latin digit. Everything else is left alone.
  ///
  /// With [separators] (the default) the Persian/Arabic separators are
  /// converted too: `٫` (decimal) → `.`, `٬` (thousands) → `,` and the Arabic
  /// comma `،` → `,`.
  static String toLatin(String input, {bool separators = true}) {
    final b = StringBuffer();
    for (final r in input.runes) {
      if (r >= _persianZero && r <= _persianZero + 9) {
        b.writeCharCode(_latinZero + (r - _persianZero));
      } else if (r >= _arabicZero && r <= _arabicZero + 9) {
        b.writeCharCode(_latinZero + (r - _arabicZero));
      } else if (separators && r == 0x066B) {
        b.write('.');
      } else if (separators && (r == 0x066C || r == 0x060C)) {
        b.write(',');
      } else {
        b.writeCharCode(r);
      }
    }
    return b.toString();
  }

  /// Replaces every Latin digit (and Arabic-Indic digit) in [input] with its
  /// Persian digit.
  ///
  /// With [separators] `.` becomes `٫` and `,` becomes `٬`. Leave it off
  /// (the default) if the text may contain ordinary punctuation.
  static String toPersian(String input, {bool separators = false}) {
    final b = StringBuffer();
    for (final r in input.runes) {
      if (r >= _latinZero && r <= _latinZero + 9) {
        b.writeCharCode(_persianZero + (r - _latinZero));
      } else if (r >= _arabicZero && r <= _arabicZero + 9) {
        b.writeCharCode(_persianZero + (r - _arabicZero));
      } else if (separators && r == 0x2E) {
        b.write('٫');
      } else if (separators && r == 0x2C) {
        b.write('٬');
      } else {
        b.writeCharCode(r);
      }
    }
    return b.toString();
  }

  /// Whether [input] contains any Persian or Arabic-Indic digit.
  static bool hasNonLatin(String input) {
    for (final r in input.runes) {
      if ((r >= _persianZero && r <= _persianZero + 9) ||
          (r >= _arabicZero && r <= _arabicZero + 9)) {
        return true;
      }
    }
    return false;
  }
}

/// String shortcuts for [Digits].
extension DigitsString on String {
  /// This text with Persian and Arabic-Indic digits (and separators) turned
  /// into Latin ones. `'۱۲۳'.latinDigits == '123'`.
  String get latinDigits => Digits.toLatin(this);

  /// This text with Latin digits turned into Persian ones.
  /// `'123'.persianDigits == '۱۲۳'`.
  String get persianDigits => Digits.toPersian(this);
}
