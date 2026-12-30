// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'amount_format.dart';
import 'amount_input_formatter.dart';
import 'amount_suggestions.dart';
import 'currency.dart';
import 'money.dart';
import 'money_field_controller.dart';
import 'money_field_messages.dart';
import 'number_to_words.dart';
import 'smart_input.dart';
import 'words_language.dart';

/// A money input that spells the amount out as you type.
///
/// * thousands separators, decimals and (optionally) Persian digits
/// * the amount **in words**, in Persian or English
///   (`one hundred twenty-three dollars and forty-five cents`)
/// * a currency picker with 23 built-in currencies, or your own list
/// * quick-add chips, min/max/required validation
/// * [smartInput]: type, paste or dictate «دو میلیون و نیم», `1.5m` or
///   «25,000,000 ریال» and get the amount
///
/// ```dart
/// MoneyWordsField(
///   initialCurrency: Currency.usd,
///   currencies: [Currency.usd, Currency.eur, Currency.gbp],
///   language: WordsLanguage.en,
///   max: Currency.usd.of(10000),
///   onChanged: (money) => print(money),
/// )
/// ```
///
/// Read or drive the value from outside with a [MoneyFieldController].
class MoneyWordsField extends StatefulWidget {
  /// Creates a [MoneyWordsField].
  const MoneyWordsField({
    super.key,
    this.controller,
    this.initialValue,
    this.initialCurrency = Currency.usd,
    this.currencies = Currency.common,
    this.exchangeRate,
    this.onChanged,
    this.onCurrencyChanged,
    this.min,
    this.max,
    this.isRequired = false,
    this.validator,
    this.messages,
    this.autovalidateMode,
    this.hint,
    this.decoration,
    this.textStyle,
    this.wordsStyle,
    this.showWords = true,
    this.showCurrencyPicker = true,
    this.quickAmounts,
    this.language,
    this.persianDigits,
    this.britishAnd = false,
    this.chequeStyle = false,
    this.showScale = false,
    this.smartInput = false,
    this.allowNegative = false,
    this.showSuggestions = false,
    this.thousandsSeparator = ',',
    this.decimalSeparator = '.',
    this.maxDigits = AmountFormat.defaultMaxDigits,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.textDirection,
  })  : assert(maxDigits > 0 && maxDigits <= AmountFormat.maxDigitsLimit),
        assert(
          controller == null || initialValue == null,
          'Provide either controller or initialValue, not both.',
        );

  /// Controls the value and currency from outside. Optional.
  final MoneyFieldController? controller;

  /// Initial amount when no [controller] is given. Its currency wins over
  /// [initialCurrency].
  final Money? initialValue;

  /// Initial currency when no [controller] and no [initialValue] are given.
  final Currency initialCurrency;

  /// The currencies the user can pick from.
  final List<Currency> currencies;

  /// Live exchange rates. Used when the user switches currency and to compare
  /// min/max limits given in another currency.
  final ExchangeRate? exchangeRate;

  /// Called when the amount or the currency changes.
  final ValueChanged<Money?>? onChanged;

  /// Called when the user picks another currency.
  final ValueChanged<Currency>? onCurrencyChanged;

  /// The smallest allowed amount. A limit in another currency is converted
  /// with [exchangeRate]; if that is impossible it is ignored.
  final Money? min;

  /// The largest allowed amount. Quick chips never push the value above it.
  final Money? max;

  /// Whether an empty field is a validation error.
  final bool isRequired;

  /// An extra validator, run after the built-in checks pass.
  final String? Function(Money? value)? validator;

  /// Validation and picker texts. Defaults to Persian or English to match
  /// [language].
  final MoneyFieldMessages? messages;

  /// When to validate. See [TextFormField.autovalidateMode].
  final AutovalidateMode? autovalidateMode;

  /// The hint text shown when empty.
  final String? hint;

  /// Overrides the decoration. Its suffix icon is replaced by the currency
  /// button.
  final InputDecoration? decoration;

  /// Style of the typed amount.
  final TextStyle? textStyle;

  /// Style of the amount-in-words line.
  final TextStyle? wordsStyle;

  /// Show the amount in words under the field.
  final bool showWords;

  /// Show the currency button (it opens the picker when there is more than one
  /// currency to choose from).
  final bool showCurrencyPicker;

  /// Chip amounts in **major** units of the selected currency. `null` uses the
  /// currency's own defaults; an empty list hides the chips.
  final List<int>? quickAmounts;

  /// The language of the amount in words, the labels and the messages.
  /// `null` follows the app locale (`fa` → Persian, anything else → English).
  final WordsLanguage? language;

  /// Show Persian digits (۰-۹). `null` means "yes when [language] is Persian".
  final bool? persianDigits;

  /// English only: write `one hundred and five` instead of `one hundred five`.
  final bool britishAnd;

  /// Close the words like a bank cheque: «فقط … تومان» / `… only`.
  final bool chequeStyle;

  /// Show a small chip with the size of the amount («۱٫۵ میلیون», `1.5M`)
  /// next to the words, from 1,000 up.
  final bool showScale;

  /// Understand amounts the way people write them, not only digits: words
  /// («دو میلیون و نیم», `half a million`), short forms (`1.5m`), and numbers
  /// with a currency or foreign separators (`1.234,56 €`).
  ///
  /// The field shows how it reads the text while you type and turns it into
  /// digits when you leave the field, press done or paste. «25,000,000 ریال»
  /// in a Toman field becomes 2,500,000. Text with two possible meanings offers
  /// both to choose from; text that is not an amount is a validation error and
  /// the value is `null`.
  ///
  /// Phones open a number pad, where only pasting makes use of this. Pass
  /// `keyboardType: TextInputType.text` to let people type words or dictate
  /// them with the microphone key. See `AmountReader`.
  final bool smartInput;

  /// Whether the amount may be negative, such as a debt or a withdrawal. A
  /// leading minus sign is then accepted, and smart input reads «منفی». Used
  /// when the widget makes its own controller; with [controller], set
  /// `allowNegative` on that controller instead.
  final bool allowNegative;

  /// While typing, offer the amounts it is probably going to be: `15` →
  /// «۱۵ هزار», «۱۵۰ هزار», «۱٫۵ میلیون». They take the place of the
  /// quick-add chips and follow [quickAmounts], [min] and [max]. See
  /// `AmountSuggestions`.
  final bool showSuggestions;

  /// The thousands separator (a single character).
  final String thousandsSeparator;

  /// The decimal separator (a single character).
  final String decimalSeparator;

  /// Maximum integer digits the user can type. Defaults to 12 and can be
  /// raised up to 36. Amounts are held as `BigInt`, so large values stay exact
  /// on every platform, including the web.
  final int maxDigits;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether to focus the field automatically.
  final bool autofocus;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// The keyboard to open. Defaults to a number pad.
  final TextInputType? keyboardType;

  /// The action button of the keyboard (next, done...).
  final TextInputAction? textInputAction;

  /// Called with the amount when the user presses that button.
  final ValueChanged<Money?>? onSubmitted;

  /// Layout direction. `null` means right-to-left for Persian, left-to-right
  /// for English.
  final TextDirection? textDirection;

  @override
  State<MoneyWordsField> createState() => _MoneyWordsFieldState();
}

class _MoneyWordsFieldState extends State<MoneyWordsField> {
  late MoneyFieldController _controller;
  late bool _ownsController;
  final TextEditingController _text = TextEditingController();
  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  BigInt? _lastMinor;
  Currency? _lastCurrency;
  String? _lastStyleKey;

  // ---- smart input: while the text is more than a plain number
  bool _isText = false;

  /// What the text can mean.
  List<SmartReading> _readings = const [];

  /// The currency to go back to when the text stops naming another one.
  Currency? _homeCurrency;

  /// The user is done, but the text is still not one clear amount.
  bool _isStuck = false;

  /// The last edit brought a whole amount at once.
  bool _pasted = false;

  /// The controller is being set from the text, so leave the text alone.
  bool _applying = false;

  // ---- suggestions
  bool _isTyping = false;

  WordsLanguage get _lang {
    final explicit = widget.language;
    if (explicit != null) return explicit;
    final code = Localizations.maybeLocaleOf(context)?.languageCode;
    return code == 'fa' ? WordsLanguage.fa : WordsLanguage.en;
  }

  bool get _persian => widget.persianDigits ?? (_lang == WordsLanguage.fa);

  TextDirection get _direction =>
      widget.textDirection ??
      (_lang == WordsLanguage.fa ? TextDirection.rtl : TextDirection.ltr);

  MoneyFieldMessages get _messages =>
      widget.messages ??
      (_lang == WordsLanguage.fa
          ? MoneyFieldMessages.fa
          : MoneyFieldMessages.en);

  @override
  void initState() {
    super.initState();
    _attachController();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) _finishText();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshText();
  }

  void _attachController() {
    final external = widget.controller;
    _ownsController = external == null;
    _controller = external ??
        MoneyFieldController(
          value: widget.initialValue,
          currency: widget.initialValue == null ? widget.initialCurrency : null,
          exchangeRate: widget.exchangeRate,
          allowNegative: widget.allowNegative,
        );
    _lastMinor = _controller.minorBig;
    _lastCurrency = _controller.currency;
    _controller.addListener(_onControllerChanged);
  }

  void _detachController() {
    _controller.removeListener(_onControllerChanged);
    if (_ownsController) _controller.dispose();
  }

  @override
  void didUpdateWidget(MoneyWordsField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChanged);
      if (widget.focusNode != null) {
        _ownFocusNode?.dispose();
        _ownFocusNode = null;
      }
      _focusNode.addListener(_onFocusChanged);
    }
    if (oldWidget.controller != widget.controller) {
      _detachController();
      _attachController();
      _endText();
      _refreshText(force: true);
    } else {
      if (_ownsController && widget.exchangeRate != null) {
        _controller.exchangeRate = widget.exchangeRate;
      }
      if (_isText && !widget.smartInput) _finishText();
      _refreshText();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _ownFocusNode?.dispose();
    _detachController();
    _text.dispose();
    super.dispose();
  }

  int get _decimals => _controller.currency.decimals;

  String get _styleKey =>
      '$_persian|${widget.thousandsSeparator}|${widget.decimalSeparator}';

  BigInt? _parse(String text) {
    final trimmed = text.trim();
    if (_controller.allowNegative && trimmed.startsWith('-')) {
      final magnitude = _parseMagnitude(trimmed.substring(1));
      return magnitude == null ? null : -magnitude;
    }
    return _parseMagnitude(trimmed);
  }

  BigInt? _parseMagnitude(String text) => AmountFormat.parseMinorBig(
        text,
        decimals: _decimals,
        maxDigits: widget.maxDigits,
        thousandsSeparator: widget.thousandsSeparator,
        decimalSeparator: widget.decimalSeparator,
      );

  String _formatMinor(BigInt? minor, {bool trimZeros = true}) =>
      AmountFormat.formatBig(
        minor,
        decimals: _decimals,
        persianDigits: _persian,
        thousandsSeparator: widget.thousandsSeparator,
        decimalSeparator: widget.decimalSeparator,
        trimZeros: trimZeros,
      );

  /// Rewrites the text only when it no longer matches the controller, so
  /// that half-typed input such as "12." is left alone.
  void _refreshText({bool force = false}) {
    final styleChanged = _lastStyleKey != _styleKey;
    _lastStyleKey = _styleKey;
    if (_isText && !force) return;
    if (force || styleChanged || _parse(_text.text) != _controller.minorBig) {
      final formatted = _formatMinor(_controller.minorBig);
      if (_text.text != formatted) {
        _text.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }
    }
  }

  void _onControllerChanged() {
    // Reset first: a listener below may well set the controller itself.
    final fromText = _applying;
    _applying = false;
    final currencyChanged = _lastCurrency != _controller.currency;
    final valueChanged = _lastMinor != _controller.minorBig;
    _lastCurrency = _controller.currency;
    _lastMinor = _controller.minorBig;

    // Someone else changed the value: show it. A currency picked for a text
    // that is not clear yet ("500 dinar") may be just what it needs.
    final reread =
        _isText && !fromText && currencyChanged && _controller.minorBig == null;
    if (!fromText && !reread) {
      final wasText = _isText;
      _endText();
      _refreshText(force: currencyChanged || wasText);
    }

    if (currencyChanged) widget.onCurrencyChanged?.call(_controller.currency);
    if (currencyChanged || valueChanged) {
      widget.onChanged?.call(_controller.money);
    }
    if (reread) {
      _homeCurrency = _controller.currency;
      _readText();
      if (!_focusNode.hasFocus) _finishText();
    }
    if (mounted) setState(() {});
  }

  void _onTextChanged(String text) {
    final pasted = _pasted;
    _pasted = false;
    _isTyping = true;
    if (!widget.smartInput || _smartFormatter.isPlain(text)) {
      final home = _homeCurrency;
      final wasText = _isText;
      _endText();
      if (wasText) {
        // "100 eur" → "100": the text no longer names a currency.
        final currency = home ?? _controller.currency;
        final minor = AmountFormat.parseMinorBig(
          text,
          decimals: currency.decimals,
          maxDigits: widget.maxDigits,
          thousandsSeparator: widget.thousandsSeparator,
          decimalSeparator: widget.decimalSeparator,
        );
        _apply(
          minor == null ? null : Money.fromBigInt(minor, currency),
          currency: currency,
        );
      } else {
        _controller.minorBig = _parse(text);
      }
      // The value may be the same while the rest is not: "100 " → "100" brings
      // back the words, "15" → "15." ends the suggestions.
      if (wasText || widget.showSuggestions) setState(() {});
      return;
    }
    _isText = true;
    _isStuck = false;
    _homeCurrency ??= _controller.currency;
    _readText();
    if (pasted && _readings.length == 1) _finishText();
  }

  // ----------------------------------------------------------- smart input

  AmountInputFormatter get _formatter => AmountInputFormatter(
        maxDigits: widget.maxDigits,
        decimals: (_homeCurrency ?? _controller.currency).decimals,
        persianDigits: _persian,
        thousandsSeparator: widget.thousandsSeparator,
        decimalSeparator: widget.decimalSeparator,
        allowNegative: _controller.allowNegative,
      );

  SmartAmountFormatter get _smartFormatter => SmartAmountFormatter(
        _formatter,
        onEdit: ({required pasted}) => _pasted = pasted,
      );

  /// Sets the controller without rewriting the text. With no [money] it goes
  /// back to [currency].
  void _apply(Money? money, {Money? from, Currency? currency}) {
    _applying = true;
    _controller.setMoney(money, convertedFrom: from);
    if (money == null && currency != null) {
      _applying = true;
      _controller.currency = currency;
    }
    _applying = false;
  }

  /// Works out what the text means and keeps it, if that is one thing.
  void _readText() {
    final home = _homeCurrency ?? _controller.currency;
    _readings = smartReadings(
      _text.text,
      current: home,
      selectable: widget.showCurrencyPicker ? widget.currencies : [home],
      rate: _controller.exchangeRate ?? widget.exchangeRate,
      maxDigits: widget.maxDigits,
      thousandsSeparator: widget.thousandsSeparator,
      decimalSeparator: widget.decimalSeparator,
      allowNegative: _controller.allowNegative,
    );
    if (_readings.length == 1) {
      _apply(_readings.single.money, from: _readings.single.from);
    } else {
      _apply(null, currency: home);
    }
    if (mounted) setState(() {});
  }

  /// Back to a plain number.
  void _endText() {
    _isText = false;
    _isStuck = false;
    _homeCurrency = null;
    _readings = const [];
  }

  /// The user is done with the text: replace it with the amount in digits.
  void _finishText() {
    if (!mounted || !_isText) return;
    if (_text.text.trim().isEmpty) {
      _endText();
      _refreshText(force: true);
    } else if (_readings.length == 1) {
      _choose(_readings.single);
      return;
    } else {
      _isStuck = true;
    }
    if (mounted) setState(() {});
  }

  void _choose(SmartReading reading) {
    _endText();
    _apply(reading.money, from: reading.from);
    _refreshText(force: true);
    if (mounted) setState(() {});
  }

  /// Why the text cannot be used, or `null`.
  String? get _textError => !_isText || _readings.length == 1
      ? null
      : _readings.isEmpty
          ? _messages.unreadable
          : _messages.whichOne;

  // ------------------------------------------------------------ validation

  BigInt? _limitInCurrent(Money limit) {
    final cur = _controller.currency;
    final rate = _controller.exchangeRate ?? widget.exchangeRate;
    if (!canConvert(limit.currency, cur, rate: rate)) return null;
    return convertMinorBig(limit.minorBig, limit.currency, cur, rate: rate);
  }

  String _describe(BigInt minor) {
    final cur = _controller.currency;
    final number = _formatMinor(minor, trimZeros: false);
    return '$number ${cur.label(persian: _lang == WordsLanguage.fa)}';
  }

  String? _validate(String? text) {
    final money = _controller.money;
    if (money == null) {
      if (_isText && (text ?? '').trim().isNotEmpty) {
        // Autovalidation runs while building. Half a word is not a mistake
        // yet, so it waits until the user leaves the field; validate() on the
        // form does not.
        final automatic = SchedulerBinding.instance.schedulerPhase ==
            SchedulerPhase.persistentCallbacks;
        if (automatic && !_isStuck && _focusNode.hasFocus) return null;
        _isStuck = true;
        return _textError;
      }
      return widget.isRequired ? _messages.empty : null;
    }
    final min = widget.min;
    if (min != null) {
      final lim = _limitInCurrent(min);
      if (lim != null && money.minorBig < lim) {
        return _messages.min(_describe(lim));
      }
    }
    final max = widget.max;
    if (max != null) {
      final lim = _limitInCurrent(max);
      if (lim != null && money.minorBig > lim) {
        return _messages.max(_describe(lim));
      }
    }
    return widget.validator?.call(money);
  }

  // ----------------------------------------------------------------- chips

  BigInt get _digitLimit =>
      BigInt.from(10).pow(widget.maxDigits + _decimals) - BigInt.one;

  void _addQuick(int major) {
    final cur = _controller.currency;
    var limit = _digitLimit;
    final max = widget.max;
    if (max != null) {
      final m = _limitInCurrent(max);
      if (m != null && m < limit) limit = m;
    }
    _controller.addBig(
      BigInt.from(major) * BigInt.from(cur.minorFactor),
      maxMinor: limit,
    );
    _stopTyping();
  }

  List<Money> _suggestions(Money? money) {
    if (!widget.showSuggestions ||
        !_isTyping ||
        !widget.enabled ||
        _isText ||
        money == null ||
        _text.text.contains(widget.decimalSeparator)) {
      return const [];
    }
    final cur = money.currency;
    Money? limit(Money? given) {
      final minor = given == null ? null : _limitInCurrent(given);
      return minor == null ? null : Money.fromBigInt(minor, cur);
    }

    final most = Money.fromBigInt(_digitLimit, cur);
    final max = limit(widget.max);
    return AmountSuggestions.of(
      money,
      quickAmounts: widget.quickAmounts,
      min: limit(widget.min),
      max: max == null || max > most ? most : max,
    );
  }

  void _stopTyping() {
    if (_isTyping && mounted) setState(() => _isTyping = false);
  }

  /// `1.5M` when that is exact, `1,234,567` otherwise.
  String _short(BigInt major) {
    final fa = _lang == WordsLanguage.fa;
    var unit = BigInt.one;
    while (major >= unit * _thousand) {
      unit *= _thousand;
    }
    return major * _thousand % unit == BigInt.zero
        ? AmountFormat.abbreviateBig(
            major,
            persian: fa,
            persianDigits: _persian,
            fractionDigits: 3,
          )
        : AmountFormat.formatBig(
            major,
            persianDigits: _persian,
            thousandsSeparator: widget.thousandsSeparator,
          );
  }

  String _long(Money money) {
    final number = money.format(
      persianDigits: _persian,
      thousandsSeparator: widget.thousandsSeparator,
      decimalSeparator: widget.decimalSeparator,
      trimZeros: money.fraction == 0,
    );
    final fa = _lang == WordsLanguage.fa;
    final label = money.currency.label(persian: fa);
    // The left-to-right mark keeps a minus on the left of Persian digits.
    final mark = fa && money.isNegative ? '\u200E' : '';
    return '$mark$number $label';
  }

  // ---------------------------------------------------------------- picker

  bool get _canPick =>
      widget.showCurrencyPicker && widget.currencies.length > 1;

  Future<void> _pickCurrency() async {
    final lang = _lang;
    final messages = _messages;
    final picked = await showModalBottomSheet<Currency>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Directionality(
        textDirection: _direction,
        child: _CurrencySheet(
          currencies: widget.currencies,
          selected: _controller.currency,
          language: lang,
          messages: messages,
        ),
      ),
    );
    if (picked != null && mounted) _controller.currency = picked;
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = _lang;
    final fa = lang == WordsLanguage.fa;
    final currency = _controller.currency;
    final money = _controller.money;
    final messages = _messages;

    final base = widget.decoration ??
        const InputDecoration(border: OutlineInputBorder());
    final decoration = base.copyWith(
      labelText: base.labelText ?? messages.label,
      hintText: base.hintText ?? widget.hint,
      suffixIcon: widget.showCurrencyPicker
          ? _CurrencyButton(
              label: currency.label(persian: fa),
              semanticsLabel: '${messages.changeCurrency} ${currency.code}',
              enabled: widget.enabled && _canPick,
              showArrow: _canPick,
              onTap: _pickCurrency,
            )
          : null,
      suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      errorText: base.errorText ?? (_isStuck ? _textError : null),
    );

    final wordsStyle = widget.wordsStyle ??
        theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary);
    final quietStyle = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final chips = widget.quickAmounts ?? currency.quickAmounts;
    final suggestions = _suggestions(money);
    final convertedFrom = _controller.convertedFrom;

    // A signed number reads left to right, or the minus lands on the far side
    // of it. The field stays where the direction of the form puts it.
    final signed = _controller.allowNegative && _text.text.startsWith('-');

    final column = Directionality(
      textDirection: _direction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _text,
            focusNode: _focusNode,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            keyboardType: widget.keyboardType ??
                TextInputType.numberWithOptions(
                  decimal: currency.decimals > 0,
                  // Without this the number keyboard has no minus key.
                  signed: _controller.allowNegative,
                ),
            textInputAction: widget.textInputAction,
            textDirection: signed ? TextDirection.ltr : _direction,
            textAlign: signed && _direction == TextDirection.rtl
                ? TextAlign.right
                : TextAlign.start,
            style: widget.textStyle,
            decoration: decoration,
            autovalidateMode: widget.autovalidateMode,
            validator: _validate,
            onChanged: _onTextChanged,
            onFieldSubmitted: (_) {
              _finishText();
              _stopTyping();
              widget.onSubmitted?.call(_controller.money);
            },
            inputFormatters: [
              if (widget.smartInput) _smartFormatter else _formatter,
            ],
          ),
          if (_isText)
            _TextReading(
              readings: [
                for (final r in _readings)
                  (label: _long(r.money), choose: () => _choose(r)),
              ],
              question: _isStuck ? null : messages.whichOne,
              isStuck: _isStuck,
              style: wordsStyle,
              quietStyle: quietStyle,
            )
          else if (widget.showWords && money != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        NumberToWords.money(
                          money,
                          language: lang,
                          britishAnd: widget.britishAnd,
                          chequeStyle: widget.chequeStyle,
                        ),
                        style: wordsStyle,
                      ),
                    ),
                  ),
                  if (widget.showScale && money.majorBig.abs() >= _thousand)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: _ScaleChip(
                        label: AmountFormat.abbreviateBig(
                          money.majorBig,
                          persian: lang == WordsLanguage.fa,
                          persianDigits: _persian,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (!_isText && money != null && convertedFrom != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
              child: Text(
                '${_long(convertedFrom)} '
                '${_isExact(convertedFrom, money) ? '=' : '≈'} '
                '${_long(money)}',
                style: quietStyle,
              ),
            ),
          if (suggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in suggestions)
                    _ChoiceChip(
                      label: _short(s.majorBig),
                      semanticsLabel: NumberToWords.money(
                        s,
                        language: lang,
                        britishAnd: widget.britishAnd,
                      ),
                      onPressed: () {
                        _controller.money = s;
                        _stopTyping();
                      },
                    ),
                ],
              ),
            )
          else if (chips.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final q in chips)
                    ActionChip(
                      label: Text(
                        '+${AmountFormat.compact(q, language: lang, persianDigits: _persian)}',
                      ),
                      onPressed: widget.enabled ? () => _addQuick(q) : null,
                    ),
                ],
              ),
            ),
        ],
      ),
    );

    // Tapping a chip is not leaving the field, so the text and the suggestions
    // stay until the choice is made.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) {
        if (!focused) _stopTyping();
      },
      child: TextFieldTapRegion(
        enabled: widget.smartInput || widget.showSuggestions,
        child: column,
      ),
    );
  }

  /// Toman to Rial and whole Rial to Toman lose nothing; rates round.
  bool _isExact(Money from, Money to) =>
      canConvert(from.currency, to.currency) &&
      to.convertTo(from.currency) == from;
}

final BigInt _thousand = BigInt.from(1000);

/// Under a text such as «دو میلیون و نیم»: the amount it stands for, or the
/// amounts it could stand for.
class _TextReading extends StatelessWidget {
  const _TextReading({
    required this.readings,
    required this.question,
    required this.isStuck,
    required this.style,
    required this.quietStyle,
  });

  final List<({String label, VoidCallback choose})> readings;
  final String? question;
  final bool isStuck;
  final TextStyle? style;
  final TextStyle? quietStyle;

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty && isStuck) return const SizedBox.shrink();
    Widget line(String text, TextStyle? style) => Padding(
          padding: const EdgeInsets.only(top: 6, left: 4, right: 4),
          child: Text(text, style: style),
        );
    return Semantics(
      liveRegion: true,
      child: switch (readings.length) {
        0 => line('…', quietStyle),
        1 => line(
            '= ${readings.single.label}',
            style?.copyWith(fontWeight: FontWeight.w600),
          ),
        _ => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (question != null) line(question!, quietStyle),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final r in readings)
                      _ChoiceChip(label: r.label, onPressed: r.choose),
                  ],
                ),
              ),
            ],
          ),
      },
    );
  }
}

/// A chip that sets the whole amount, unlike the outlined ones that add to it.
class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
  });

  final String label;
  final String? semanticsLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ActionChip(
      label: Text(label, semanticsLabel: semanticsLabel),
      labelStyle: Theme.of(context)
          .textTheme
          .labelLarge
          ?.copyWith(color: scheme.onSecondaryContainer),
      backgroundColor: scheme.secondaryContainer,
      side: BorderSide.none,
      onPressed: onPressed,
    );
  }
}

class _ScaleChip extends StatelessWidget {
  const _ScaleChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primary.withAlpha(26),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

class _CurrencyButton extends StatelessWidget {
  const _CurrencyButton({
    required this.label,
    required this.semanticsLabel,
    required this.enabled,
    required this.showArrow,
    required this.onTap,
  });

  final String label;
  final String semanticsLabel;
  final bool enabled;
  final bool showArrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                if (showArrow) ...[
                  const SizedBox(width: 2),
                  const Icon(Icons.arrow_drop_down, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrencySheet extends StatefulWidget {
  const _CurrencySheet({
    required this.currencies,
    required this.selected,
    required this.language,
    required this.messages,
  });

  final List<Currency> currencies;
  final Currency selected;
  final WordsLanguage language;
  final MoneyFieldMessages messages;

  @override
  State<_CurrencySheet> createState() => _CurrencySheetState();
}

class _CurrencySheetState extends State<_CurrencySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final fa = widget.language == WordsLanguage.fa;
    final q = _query.trim().toLowerCase();
    final items = widget.currencies.where((c) {
      if (q.isEmpty) return true;
      return c.code.toLowerCase().contains(q) ||
          c.nameEn.toLowerCase().contains(q) ||
          c.nameFa.contains(q);
    }).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  widget.messages.pickCurrency,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (widget.currencies.length > 8)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: widget.messages.searchCurrency,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final c = items[i];
                    final selected = c == widget.selected;
                    return ListTile(
                      selected: selected,
                      title: Text(fa ? c.nameFa : c.nameEn),
                      subtitle: Text(c.code),
                      leading: SizedBox(
                        width: 44,
                        child: Text(
                          c.symbol,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      trailing: selected ? const Icon(Icons.check) : null,
                      onTap: () => Navigator.of(context).pop(c),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
