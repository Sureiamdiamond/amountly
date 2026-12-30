// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'amount_format.dart';
import 'money.dart';
import 'words_language.dart';

/// Shows a [Money] value as read-only text: the amount with its currency and,
/// if you want, the amount in words underneath.
///
/// Good for transaction lists, receipts and confirmation screens:
///
/// ```dart
/// MoneyText(
///   const Money(1500000, Currency.irt),
///   showWords: true,
///   chequeStyle: true,
/// )
/// // ۱,۵۰۰,۰۰۰ تومان
/// // فقط یک میلیون و پانصد هزار تومان
/// ```
class MoneyText extends StatelessWidget {
  /// Creates a read-only view of [money].
  const MoneyText(
    this.money, {
    super.key,
    this.language,
    this.persianDigits,
    this.showCurrency = true,
    this.showWords = false,
    this.chequeStyle = false,
    this.britishAnd = false,
    this.abbreviate = false,
    this.trimZeros = false,
    this.thousandsSeparator = ',',
    this.decimalSeparator = '.',
    this.style,
    this.wordsStyle,
    this.textAlign,
  });

  /// The amount to show.
  final Money money;

  /// The language of the currency label and the words. Defaults to Persian
  /// when the app locale is `fa`, English otherwise.
  final WordsLanguage? language;

  /// Persian digits (۰-۹) or Latin. Defaults to Persian for Persian text.
  final bool? persianDigits;

  /// Add the currency after the number (`تومان` or `USD`).
  final bool showCurrency;

  /// Show the amount in words under the number.
  final bool showWords;

  /// Close the words like a bank cheque: «فقط … تومان» / `… only`.
  final bool chequeStyle;

  /// Say "and" after hundreds in English, as in British English.
  final bool britishAnd;

  /// Write the number short: `۱٫۵ میلیون` or `1.5M` (see
  /// [AmountFormat.abbreviateBig]). Whole units only, the fraction is cut.
  final bool abbreviate;

  /// Drop a trailing `.00`.
  final bool trimZeros;

  /// The thousands separator.
  final String thousandsSeparator;

  /// The decimal separator.
  final String decimalSeparator;

  /// Style of the number.
  final TextStyle? style;

  /// Style of the words. Defaults to a small text in the primary color.
  final TextStyle? wordsStyle;

  /// Alignment of the texts.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = language ??
        (Localizations.maybeLocaleOf(context)?.languageCode == 'fa'
            ? WordsLanguage.fa
            : WordsLanguage.en);
    final fa = lang == WordsLanguage.fa;
    final digits = persianDigits ?? fa;

    final number = abbreviate
        ? AmountFormat.abbreviateBig(
            money.majorBig,
            persian: fa,
            persianDigits: digits,
          )
        : money.format(
            persianDigits: digits,
            thousandsSeparator: thousandsSeparator,
            decimalSeparator: decimalSeparator,
            trimZeros: trimZeros,
          );
    // The left-to-right mark keeps a minus on the left of Persian digits.
    final signed = fa && money.isNegative ? '\u200E$number' : number;
    final label =
        showCurrency ? '$signed ${money.currency.label(persian: fa)}' : signed;

    return Directionality(
      textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: style, textAlign: textAlign),
          if (showWords)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                money.toWords(
                  language: lang,
                  britishAnd: britishAnd,
                  chequeStyle: chequeStyle,
                ),
                textAlign: textAlign,
                style: wordsStyle ??
                    theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.primary),
              ),
            ),
        ],
      ),
    );
  }
}
