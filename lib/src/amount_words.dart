import 'amount_format.dart';
import 'currency.dart';
import 'digits.dart';
import 'money.dart';
import 'number_to_words.dart';
import 'words_language.dart';

/// Spells the amount found in a piece of text, without any widget.
///
/// Handy for a plain `TextField` you already have (or a server-driven UI
/// engine): read its text, get the words.
///
/// ```dart
/// AmountWords.fromText('۱۲۳٬۰۰۰', currency: Currency.irt);
/// // صد و بیست و سه هزار تومان
/// ```
abstract final class AmountWords {
  /// The amount in [text] spelled out in [language], or `null` when [text]
  /// holds no digits.
  ///
  /// Persian and Arabic-Indic digits and separators are understood, so the
  /// text can be typed with any keyboard. The text is read as a whole amount
  /// in major units with an optional fraction (`12.34`), up to [maxDigits]
  /// integer digits.
  static String? fromText(
    String text, {
    required Currency currency,
    WordsLanguage language = WordsLanguage.fa,
    bool britishAnd = false,
    int maxDigits = AmountFormat.defaultMaxDigits,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    final minor = AmountFormat.parseMinorBig(
      Digits.toLatin(text),
      decimals: currency.decimals,
      maxDigits: maxDigits,
      thousandsSeparator: thousandsSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (minor == null) return null;
    return NumberToWords.money(
      Money.fromBigInt(minor, currency),
      language: language,
      britishAnd: britishAnd,
    );
  }
}
