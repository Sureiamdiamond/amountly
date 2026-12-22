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
  /// integer digits. `/` is accepted as a decimal separator too (the Persian
  /// keyboard has no `.` on the digits row).
  ///
  /// [currency] is what the field holds; [wordsCurrency] is what the words
  /// say. Use it when they differ, e.g. a field typed in Rial that reads in
  /// Toman: `fromText(text, currency: Currency.irr, wordsCurrency: Currency.irt)`.
  /// Toman and Rial convert exactly; other pairs keep the numeric amount
  /// unless you pass [rate].
  ///
  /// Only the digits in [text] count. If it may hold words as well
  /// («۲ میلیون و ۵۰۰ هزار») use `AmountReader.read(...)?.toWords()`.
  ///
  /// With [nullIfZero] a zero amount returns `null` instead of «صفر تومان»
  /// (after the conversion, so 5 Rial read in Toman is zero).
  ///
  /// With [chequeStyle] the words are closed like on a cheque («فقط … تومان»).
  ///
  /// [omitOneBeforeThousand] (Persian) writes 1,000 as «هزار»; set it to
  /// `false` for «یک هزار».
  static String? fromText(
    String text, {
    required Currency currency,
    Currency? wordsCurrency,
    ExchangeRate? rate,
    WordsLanguage language = WordsLanguage.fa,
    bool britishAnd = false,
    bool omitOneBeforeThousand = true,
    bool nullIfZero = false,
    bool chequeStyle = false,
    int maxDigits = AmountFormat.defaultMaxDigits,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    var minor = AmountFormat.parseMinorBig(
      Digits.toLatin(text),
      decimals: currency.decimals,
      maxDigits: maxDigits,
      thousandsSeparator: thousandsSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (minor == null) return null;
    final target = wordsCurrency ?? currency;
    if (target != currency) {
      minor = convertMinorBig(minor, currency, target, rate: rate);
    }
    if (nullIfZero && minor == BigInt.zero) return null;
    return NumberToWords.money(
      Money.fromBigInt(minor, target),
      language: language,
      britishAnd: britishAnd,
      omitOneBeforeThousand: omitOneBeforeThousand,
      chequeStyle: chequeStyle,
    );
  }
}
