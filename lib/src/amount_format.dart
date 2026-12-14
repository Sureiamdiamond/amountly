import 'digits.dart';
import 'words_language.dart';

/// The result of re-formatting text while the user is typing.
final class AmountEdit {
  /// Creates an [AmountEdit].
  const AmountEdit(this.text, this.cursor);

  /// The formatted text to show in the field.
  final String text;

  /// The caret offset inside [text].
  final int cursor;

  @override
  String toString() => 'AmountEdit("$text", cursor: $cursor)';
}

class _Scan {
  const _Scan(this.intDigits, this.fracDigits, this.hasDot, this.before);

  /// Latin digits of the integer part, without leading zeros. Empty if the
  /// text had no number at all.
  final String intDigits;
  final String fracDigits;
  final bool hasDot;

  /// Number of significant characters (digits and the decimal point) that sat
  /// before the caret.
  final int before;
}

/// Pure-Dart helpers for digits, grouping and parsing. No Flutter needed.
final class AmountFormat {
  AmountFormat._();

  /// Default number of integer digits accepted by the field (12). The field
  /// lets you raise it up to [maxDigitsLimit].
  static const int defaultMaxDigits = 12;

  /// The most integer digits that can be typed and spelled out (36).
  static const int maxDigitsLimit = 36;

  /// Replaces every Latin digit in [input] with its Persian equivalent.
  static String toPersianDigits(String input) {
    final b = StringBuffer();
    for (final r in input.runes) {
      if (r >= 0x30 && r <= 0x39) {
        b.writeCharCode(0x06F0 + (r - 0x30));
      } else {
        b.writeCharCode(r);
      }
    }
    return b.toString();
  }

  /// Keeps only digits from [input] and returns them as Latin digits.
  ///
  /// Persian (۰-۹) and Arabic-Indic (٠-٩) digits are converted.
  static String digitsOnly(String input) {
    final b = StringBuffer();
    for (final r in input.runes) {
      final d = _digitValue(r);
      if (d >= 0) b.writeCharCode(0x30 + d);
    }
    return b.toString();
  }

  static int _digitValue(int r) {
    if (r >= 0x30 && r <= 0x39) return r - 0x30;
    if (r >= 0x06F0 && r <= 0x06F9) return r - 0x06F0;
    if (r >= 0x0660 && r <= 0x0669) return r - 0x0660;
    return -1;
  }

  // Characters a user may type as a decimal point.
  static bool _isDecimalChar(
    String ch,
    String thousands,
    String decimalSeparator,
  ) {
    if (ch == decimalSeparator) return true;
    if (ch == '٫') return true; // Arabic decimal separator ٫
    if ((ch == '.' || ch == '/') && ch != thousands) return true;
    return false;
  }

  /// A short form of a whole amount: `1500000` → `۱٫۵ میلیون` (Persian) or
  /// `1.5M` (English).
  ///
  /// Uses thousand, million, billion and trillion; bigger amounts stay in
  /// trillions (`5000T`). The fraction is cut, not rounded, to
  /// [fractionDigits] (default 1) and trailing zeros are dropped. Amounts
  /// under 1,000 are written as they are. [persianDigits] defaults to
  /// [persian].
  static String abbreviate(
    int value, {
    bool persian = true,
    int fractionDigits = 1,
    bool? persianDigits,
  }) =>
      abbreviateBig(
        BigInt.from(value),
        persian: persian,
        fractionDigits: fractionDigits,
        persianDigits: persianDigits,
      );

  /// Like [abbreviate] but for a [BigInt], exact on every platform.
  static String abbreviateBig(
    BigInt value, {
    bool persian = true,
    int fractionDigits = 1,
    bool? persianDigits,
  }) {
    final fd = fractionDigits < 0 ? 0 : fractionDigits;
    final abs = value.abs();
    var text = abs.toString();
    var unit = '';
    final steps = <(int, String, String)>[
      (12, 'T', 'تریلیون'),
      (9, 'B', 'میلیارد'),
      (6, 'M', 'میلیون'),
      (3, 'K', 'هزار'),
    ];
    for (final (exp, en, fa) in steps) {
      final u = BigInt.from(10).pow(exp);
      if (abs < u) continue;
      final whole = abs ~/ u;
      final frac = ((abs % u) * BigInt.from(10).pow(fd)) ~/ u;
      var f = fd == 0 ? '' : frac.toString().padLeft(fd, '0');
      f = f.replaceFirst(RegExp(r'0+$'), '');
      text = f.isEmpty ? '$whole' : '$whole.$f';
      unit = persian ? ' $fa' : en;
      break;
    }
    final fa = persianDigits ?? persian;
    if (fa) {
      text = Digits.toPersian(text).replaceAll('.', '٫');
    }
    return '${value.isNegative ? '-' : ''}$text$unit';
  }

  /// Whether [a] and [b] hold the same amount, whatever the digits
  /// (`۱۲۳٬۰۰۰` equals `123000`) or grouping. Both empty (no digits) are equal.
  ///
  /// Handy to keep a field and a store in sync without fighting over
  /// formatting.
  static bool valuesEqual(
    String a,
    String b, {
    int decimals = 0,
    int maxDigits = maxDigitsLimit,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    BigInt? p(String t) => parseMinorBig(
          Digits.toLatin(t),
          decimals: decimals,
          maxDigits: maxDigits,
          thousandsSeparator: thousandsSeparator,
          decimalSeparator: decimalSeparator,
        );
    return p(a) == p(b);
  }

  /// Groups a string of Latin [digits] by three using [separator].
  static String group(String digits, {String separator = ','}) {
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) b.write(separator);
      b.write(digits[i]);
    }
    return b.toString();
  }

  static _Scan _scan(
    String text,
    int cursor, {
    required int maxIntDigits,
    required int decimals,
    required String thousands,
    required String decimalSeparator,
  }) {
    final end = (cursor < 0 || cursor > text.length) ? text.length : cursor;
    final intB = StringBuffer();
    final fracB = StringBuffer();
    var hasDot = false;
    var dotBefore = false;
    var intBefore = 0;
    var fracBefore = 0;
    var fracCount = 0;

    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      final d = _digitValue(text.codeUnitAt(i));
      if (d >= 0) {
        if (hasDot) {
          if (fracCount < decimals) {
            fracB.writeCharCode(0x30 + d);
            fracCount++;
            if (i < end) fracBefore++;
          }
        } else {
          intB.writeCharCode(0x30 + d);
          if (i < end) intBefore++;
        }
      } else if (!hasDot && _isDecimalChar(ch, thousands, decimalSeparator)) {
        // With no decimals the point just ends the number: "12.5" → 12.
        hasDot = true;
        if (decimals > 0 && i < end) dotBefore = true;
      }
    }
    hasDot = hasDot && decimals > 0;

    var intDigits = intB.toString();
    var stripped = 0;
    while (stripped < intDigits.length - 1 && intDigits[stripped] == '0') {
      stripped++;
    }
    intDigits = intDigits.substring(stripped);
    intBefore = intBefore - stripped;
    if (intBefore < 0) intBefore = 0;

    if (intDigits.isEmpty) {
      if (!hasDot) return const _Scan('', '', false, 0);
      // ".5" → "0.5"
      intDigits = '0';
      intBefore = dotBefore ? 1 : 0;
    }
    if (intDigits.length > maxIntDigits) {
      intDigits = intDigits.substring(0, maxIntDigits);
    }
    if (intBefore > intDigits.length) intBefore = intDigits.length;

    return _Scan(
      intDigits,
      fracB.toString(),
      hasDot,
      intBefore + (dotBefore ? 1 : 0) + fracBefore,
    );
  }

  /// Re-formats [text] after an edit and works out where the caret belongs.
  ///
  /// [cursor] is the caret offset in [text] (use a negative value for "end").
  /// The caret stays next to the same digit it was next to before formatting.
  /// Anything that is not a digit or a decimal point is dropped.
  static AmountEdit edit(
    String text,
    int cursor, {
    int maxDigits = defaultMaxDigits,
    int decimals = 0,
    bool persianDigits = true,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    assert(thousandsSeparator.length == 1 && decimalSeparator.length == 1);
    assert(thousandsSeparator != decimalSeparator);
    final s = _scan(
      text,
      cursor,
      maxIntDigits: maxDigits,
      decimals: decimals,
      thousands: thousandsSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (s.intDigits.isEmpty) return const AmountEdit('', 0);

    final raw = group(s.intDigits, separator: thousandsSeparator) +
        (s.hasDot ? decimalSeparator + s.fracDigits : '');
    final display = persianDigits ? toPersianDigits(raw) : raw;

    var offset = 0;
    if (s.before > 0) {
      var counted = 0;
      for (var i = 0; i < raw.length; i++) {
        if (raw[i] != thousandsSeparator) counted++;
        if (counted == s.before) {
          offset = i + 1;
          break;
        }
      }
    }
    return AmountEdit(display, offset);
  }

  /// Parses typed text to **minor units** (cents, fils...), or `null` when the
  /// text has no number.
  ///
  /// `"12.5"` with `decimals: 2` is `1250`. The result is an `int`, so it is
  /// capped at 15 digits (safe on the web); use [parseMinorBig] for more.
  static int? parseMinor(
    String text, {
    int decimals = 0,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    final s = _scan(
      text,
      -1,
      maxIntDigits: 15 - decimals,
      decimals: decimals,
      thousands: thousandsSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (s.intDigits.isEmpty) return null;
    return int.tryParse(s.intDigits + s.fracDigits.padRight(decimals, '0'));
  }

  /// Like [parseMinor] but returns a [BigInt], exact on every platform.
  ///
  /// At most [maxDigits] integer digits are read.
  static BigInt? parseMinorBig(
    String text, {
    int decimals = 0,
    int maxDigits = maxDigitsLimit,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    final s = _scan(
      text,
      -1,
      maxIntDigits: maxDigits,
      decimals: decimals,
      thousands: thousandsSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (s.intDigits.isEmpty) return null;
    return BigInt.tryParse(s.intDigits + s.fracDigits.padRight(decimals, '0'));
  }

  /// Formats [minor] units for display, e.g. `1234567` with `decimals: 2` →
  /// `12,345.67`.
  ///
  /// With [trimZeros] a trailing `.00` (or `.50` → `.5`) is dropped.
  /// Returns an empty string for `null`.
  static String format(
    int? minor, {
    int decimals = 0,
    bool persianDigits = true,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
    bool trimZeros = false,
  }) =>
      formatBig(
        minor == null ? null : BigInt.from(minor),
        decimals: decimals,
        persianDigits: persianDigits,
        thousandsSeparator: thousandsSeparator,
        decimalSeparator: decimalSeparator,
        trimZeros: trimZeros,
      );

  /// Like [format] but for a [BigInt], exact on every platform.
  static String formatBig(
    BigInt? minor, {
    int decimals = 0,
    bool persianDigits = true,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
    bool trimZeros = false,
  }) {
    if (minor == null) return '';
    final factor = BigInt.from(10).pow(decimals);
    final abs = minor.abs();
    final intPart = (abs ~/ factor).toString();
    var frac =
        decimals == 0 ? '' : (abs % factor).toString().padLeft(decimals, '0');
    if (trimZeros) {
      while (frac.endsWith('0')) {
        frac = frac.substring(0, frac.length - 1);
      }
    }
    final raw = (minor.isNegative ? '-' : '') +
        group(intPart, separator: thousandsSeparator) +
        (frac.isEmpty ? '' : decimalSeparator + frac);
    return persianDigits ? toPersianDigits(raw) : raw;
  }

  /// A short label for quick-add chips from a whole [major] amount:
  /// `۱۰۰ هزار`, `۲ میلیون` in Persian, `100K`, `2M` in English.
  static String compact(
    int major, {
    WordsLanguage language = WordsLanguage.en,
    bool persianDigits = false,
  }) {
    String digits(int n) => persianDigits ? toPersianDigits('$n') : '$n';
    final fa = language == WordsLanguage.fa;
    if (major != 0 && major % 1000000000 == 0) {
      final n = digits(major ~/ 1000000000);
      return fa ? '$n میلیارد' : '${n}B';
    }
    if (major != 0 && major % 1000000 == 0) {
      final n = digits(major ~/ 1000000);
      return fa ? '$n میلیون' : '${n}M';
    }
    if (major != 0 && major % 1000 == 0) {
      final n = digits(major ~/ 1000);
      return fa ? '$n هزار' : '${n}K';
    }
    return format(major, persianDigits: persianDigits);
  }
}
