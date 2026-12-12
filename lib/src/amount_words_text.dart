// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'amount_format.dart';
import 'amount_words.dart';
import 'currency.dart';
import 'words_language.dart';

/// Shows, under any text field, the amount typed in it spelled out in words.
///
/// Use it when you already have your own field (with its own decoration,
/// validation and form binding) and only want the words:
///
/// ```dart
/// Column(children: [
///   TextField(
///     controller: controller,
///     keyboardType: TextInputType.number,
///     inputFormatters: const [LatinDigitsInputFormatter()],
///   ),
///   AmountWordsText(
///     controller: controller,
///     currency: Currency.irt,
///     language: WordsLanguage.fa,
///   ),
/// ])
/// ```
///
/// It shows nothing while the field holds no digits. Persian and Latin
/// digits both work.
class AmountWordsText extends StatelessWidget {
  /// Creates the words line for [controller].
  const AmountWordsText({
    super.key,
    required this.controller,
    required this.currency,
    this.language,
    this.britishAnd = false,
    this.maxDigits = AmountFormat.defaultMaxDigits,
    this.thousandsSeparator = ',',
    this.decimalSeparator = '.',
    this.style,
    this.textAlign,
    this.padding = const EdgeInsets.only(top: 6, left: 4, right: 4),
  });

  /// The controller of the field to read.
  final TextEditingController controller;

  /// The currency the amount is in.
  final Currency currency;

  /// The language of the words. Defaults to Persian when the app locale is
  /// `fa`, English otherwise.
  final WordsLanguage? language;

  /// Say "and" after hundreds in English, as in British English.
  final bool britishAnd;

  /// Integer digits to read, up to 36.
  final int maxDigits;

  /// The thousands separator the field uses.
  final String thousandsSeparator;

  /// The decimal separator the field uses.
  final String decimalSeparator;

  /// Style of the words. Defaults to a small text in the primary color.
  final TextStyle? style;

  /// Alignment of the words.
  final TextAlign? textAlign;

  /// Space around the words.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = language ??
        (Localizations.maybeLocaleOf(context)?.languageCode == 'fa'
            ? WordsLanguage.fa
            : WordsLanguage.en);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final words = AmountWords.fromText(
          value.text,
          currency: currency,
          language: lang,
          britishAnd: britishAnd,
          maxDigits: maxDigits,
          thousandsSeparator: thousandsSeparator,
          decimalSeparator: decimalSeparator,
        );
        if (words == null) return const SizedBox.shrink();
        return Directionality(
          textDirection:
              lang == WordsLanguage.fa ? TextDirection.rtl : TextDirection.ltr,
          child: Padding(
            padding: padding,
            child: Semantics(
              liveRegion: true,
              child: Text(
                words,
                textAlign: textAlign,
                style: style ??
                    theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.primary),
              ),
            ),
          ),
        );
      },
    );
  }
}
