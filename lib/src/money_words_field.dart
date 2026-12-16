// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'amount_format.dart';
import 'amount_input_formatter.dart';
import 'currency.dart';
import 'money.dart';
import 'money_field_controller.dart';
import 'money_field_messages.dart';
import 'number_to_words.dart';
import 'words_language.dart';

/// A money input that spells the amount out as you type.
///
/// * thousands separators, decimals and (optionally) Persian digits
/// * the amount **in words**, in Persian or English
///   (`one hundred twenty-three dollars and forty-five cents`)
/// * a currency picker with 23 built-in currencies, or your own list
/// * quick-add chips, min/max/required validation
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
    this.thousandsSeparator = ',',
    this.decimalSeparator = '.',
    this.maxDigits = AmountFormat.defaultMaxDigits,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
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

  BigInt? _lastMinor;
  Currency? _lastCurrency;
  String? _lastStyleKey;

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
    if (oldWidget.controller != widget.controller) {
      _detachController();
      _attachController();
      _refreshText(force: true);
    } else {
      if (_ownsController && widget.exchangeRate != null) {
        _controller.exchangeRate = widget.exchangeRate;
      }
      _refreshText();
    }
  }

  @override
  void dispose() {
    _detachController();
    _text.dispose();
    super.dispose();
  }

  int get _decimals => _controller.currency.decimals;

  String get _styleKey =>
      '$_persian|${widget.thousandsSeparator}|${widget.decimalSeparator}';

  BigInt? _parse(String text) => AmountFormat.parseMinorBig(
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
    final currencyChanged = _lastCurrency != _controller.currency;
    final valueChanged = _lastMinor != _controller.minorBig;
    _lastCurrency = _controller.currency;
    _lastMinor = _controller.minorBig;

    _refreshText(force: currencyChanged);

    if (currencyChanged) widget.onCurrencyChanged?.call(_controller.currency);
    if (currencyChanged || valueChanged) {
      widget.onChanged?.call(_controller.money);
    }
    if (mounted) setState(() {});
  }

  void _onTextChanged(String text) {
    _controller.minorBig = _parse(text);
  }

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

  String? _validate(String? _) {
    final money = _controller.money;
    if (money == null) {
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
    );

    final wordsStyle = widget.wordsStyle ??
        theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary);
    final chips = widget.quickAmounts ?? currency.quickAmounts;

    return Directionality(
      textDirection: _direction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _text,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            keyboardType: TextInputType.numberWithOptions(
              decimal: currency.decimals > 0,
            ),
            textDirection: _direction,
            style: widget.textStyle,
            decoration: decoration,
            autovalidateMode: widget.autovalidateMode,
            validator: _validate,
            onChanged: _onTextChanged,
            inputFormatters: [
              AmountInputFormatter(
                maxDigits: widget.maxDigits,
                decimals: currency.decimals,
                persianDigits: _persian,
                thousandsSeparator: widget.thousandsSeparator,
                decimalSeparator: widget.decimalSeparator,
              ),
            ],
          ),
          if (widget.showWords && money != null)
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
          if (chips.isNotEmpty)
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
  }
}

final BigInt _thousand = BigInt.from(1000);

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
