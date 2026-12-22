// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:amountly/amountly.dart';

const _green = Color(0xFF14804A);
const _deepGreen = Color(0xFF0B4A2C);
const _amber = Color(0xFFF5B800);
const _paper = Color(0xFFF1F7F3);

void main() => runApp(const DemoApp());

/// The live demo: every feature of Amountly on one mobile-sized page.
class DemoApp extends StatelessWidget {
  /// Creates the demo app.
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amountly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Vazirmatn',
        colorSchemeSeed: _green,
        scaffoldBackgroundColor: _paper,
      ),
      home: const DemoPage(),
    );
  }
}

/// The single demo page.
class DemoPage extends StatefulWidget {
  /// Creates the page.
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  WordsLanguage _lang = WordsLanguage.en;

  @override
  Widget build(BuildContext context) {
    final fa = _lang == WordsLanguage.fa;
    String t(String en, String faText) => fa ? faText : en;

    return Directionality(
      textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFDDEFE4), _paper],
            ),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _Hero(
                    lang: _lang,
                    onLang: (l) => setState(() => _lang = l),
                  ),
                  _Grid(
                    footer: _Footer(lang: _lang),
                    children: [
                      _Section(
                        icon: Icons.auto_fix_high,
                        title: t('Smart input: write it your way',
                            'ورودی هوشمند: هر جور بنویسی می‌خواند'),
                        subtitle: t(
                          'Words, short forms and pasted text become the '
                              'amount. Type "half a million" or tap an '
                              'example. Try 12.500 too: two meanings, so it '
                              'asks.',
                          'حروف، شکل کوتاه و متن پیست‌شده به مبلغ تبدیل '
                              'می‌شود. بنویس «نیم میلیون» یا یک نمونه را '
                              'بزن. «دو میلیون و پانصد» دو معنی دارد، پس '
                              'می‌پرسد.',
                        ),
                        code: "MoneyWordsField(\n"
                            "  smartInput: true,\n"
                            "  keyboardType: TextInputType.text,\n"
                            ")\n"
                            "// or without the widget\n"
                            "AmountReader.read('2.5 million',\n"
                            "    currency: Currency.usd);",
                        child: _SmartDemo(lang: _lang),
                      ),
                      _Section(
                        icon: Icons.bolt,
                        title: t('Suggestions while typing',
                            'پیشنهاد مبلغ هنگام تایپ'),
                        subtitle: t(
                          'Type 25 and pick 25K, 250K or 2.5M. No zeros to '
                              'count.',
                          'بنویس ۱۵ و از ۱۵ هزار، ۱۵۰ هزار یا ۱٫۵ میلیون '
                              'انتخاب کن. دیگر صفر نمی‌شماری.',
                        ),
                        code: "MoneyWordsField(\n"
                            "  showSuggestions: true,\n"
                            "  quickAmounts: [100000, 500000, 1000000],\n"
                            ")",
                        child: _SuggestDemo(lang: _lang),
                      ),
                      _Section(
                        icon: Icons.keyboard_alt_outlined,
                        title: t('Type, see it spelled out',
                            'تایپ کن، به حروف ببین'),
                        subtitle: t(
                          'The amount is written in words under the number, '
                              'with quick-add chips and a currency picker.',
                          'مبلغ زیر عدد به حروف نوشته می‌شود؛ با چیپ‌های '
                              'افزودن سریع و انتخاب ارز.',
                        ),
                        code: "MoneyWordsField(\n"
                            "  language: WordsLanguage.en,\n"
                            "  onChanged: (money) => print(money),\n"
                            ")",
                        child: _BasicDemo(lang: _lang),
                      ),
                      _Section(
                        icon: Icons.translate,
                        title: t('Persian words & Toman', 'فارسی و تومان'),
                        subtitle: t(
                          'Persian words and digits, right-to-left, with '
                              'Toman and Rial.',
                          'حروف و ارقام فارسی، راست‌به‌چپ، با تومان و ریال.',
                        ),
                        code: "MoneyWordsField(\n"
                            "  language: WordsLanguage.fa,\n"
                            "  initialCurrency: Currency.irt,\n"
                            ")",
                        child: const _PersianDemo(),
                      ),
                      _Section(
                        icon: Icons.currency_exchange,
                        title: t('Switch currency, keep it exact',
                            'تغییر ارز، با تبدیل دقیق'),
                        subtitle: t(
                          'Pick another currency and the amount converts '
                              'with your own rates (demo rates here).',
                          'ارز را عوض کن و مبلغ با نرخ خودت تبدیل می‌شود '
                              '(نرخ‌های این‌جا آزمایشی‌اند).',
                        ),
                        code: "MoneyWordsField(\n"
                            "  exchangeRate: (from, to) =>\n"
                            "      myRates.lookup(from.code, to.code),\n"
                            ")",
                        child: _ConvertDemo(lang: _lang),
                      ),
                      _Section(
                        icon: Icons.rule,
                        title: t('Validation', 'اعتبارسنجی'),
                        subtitle: t(
                          'Required, min, max and your own rules. Try 2, '
                              '12 or 99999.',
                          'اجباری، حداقل، حداکثر و قانون‌های خودت. '
                              '۲ و ۱۲ و ۹۹۹۹۹ را امتحان کن.',
                        ),
                        code: "MoneyWordsField(\n"
                            "  isRequired: true,\n"
                            "  min: Currency.usd.of(10),\n"
                            "  max: Currency.usd.of(5000),\n"
                            "  validator: MoneyValidators.multipleOf(\n"
                            "    500, 'Use a multiple of 5'),\n"
                            ")",
                        child: _ValidationDemo(lang: _lang),
                      ),
                      _Section(
                        icon: Icons.api,
                        title: t('Persian on screen, Latin to the API',
                            'فارسی روی صفحه، لاتین برای API'),
                        subtitle: t(
                          'Backends cannot parse Persian digits. The '
                              'controller always gives clean Latin values.',
                          'بک‌اند ارقام فارسی را نمی‌خواند. کنترلر همیشه '
                              'مقدار لاتین تمیز می‌دهد.',
                        ),
                        code: "controller.apiValue;  // \"1250000\"\n"
                            "controller.toJson();\n"
                            "// {amount: 1250000, minor: 1250000,\n"
                            "//  currency: IRT, decimals: 0}",
                        child: const _ApiDemo(),
                      ),
                      _Section(
                        icon: Icons.all_inclusive,
                        title: t('Huge amounts stay exact',
                            'مبلغ‌های خیلی بزرگ هم دقیق می‌مانند'),
                        subtitle: t(
                          'maxDigits defaults to 12; raise it up to 36. '
                              'Amounts are BigInt inside, so web and mobile '
                              'agree.',
                          'پیش‌فرض maxDigits برابر ۱۲ است؛ تا ۳۶ بالا ببر. '
                              'مبلغ داخل پکیج BigInt است، پس وب و موبایل '
                              'یکی‌اند.',
                        ),
                        code: "MoneyWordsField(maxDigits: 20)\n"
                            "controller.minorBig; // BigInt, exact",
                        child: _BigDemo(lang: _lang),
                      ),
                      _Section(
                        icon: Icons.pin_outlined,
                        title: t('Use it without the widget',
                            'بدون ویجت هم کار می‌کند'),
                        subtitle: t(
                          'Digit formatters for any TextField, and Money '
                              'math + words for receipts, PDFs and SMS.',
                          'فرمتر ارقام برای هر TextField، و حساب و حروف '
                              'Money برای رسید و PDF و پیامک.',
                        ),
                        code: "TextField(inputFormatters: const [\n"
                            "  PersianDigitsInputFormatter()]);\n"
                            "phone.latinText;  // \"0912...\"\n"
                            "(Money(1050, usd) + Money(250, usd))\n"
                            "  .toWords();",
                        child: _PlainDemo(lang: _lang),
                      ),
                      _Section(
                        icon: Icons.account_balance,
                        title: t('Pounds, pence & British "and"', 'پوند و پنس'),
                        subtitle: t(
                          'Real minor units and plurals: one penny, two '
                              'pence.',
                          'واحدهای کوچک و جمع واقعی: یک پنی، دو پنس.',
                        ),
                        code: "MoneyWordsField(\n"
                            "  initialCurrency: Currency.gbp,\n"
                            "  britishAnd: true,\n"
                            ")",
                        child: const _BritishDemo(),
                      ),
                      _Section(
                        icon: Icons.receipt_long,
                        title: t('Cheque style, scale chip & MoneyText',
                            'سبک چک، چیپ مقیاس و MoneyText'),
                        subtitle: t(
                          'Close the words like a bank cheque, show the size '
                              'of the amount, and print it read-only with '
                              'MoneyText.',
                          'حروف را مثل چک بانکی ببند، اندازه مبلغ را نشان '
                              'بده و با MoneyText فقط‌خواندنی چاپش کن.',
                        ),
                        code: "MoneyWordsField(\n"
                            "  chequeStyle: true,  // «فقط … تومان»\n"
                            "  showScale: true,    // «۱٫۵ میلیون»\n"
                            ")\n"
                            "MoneyText(money, showWords: true);",
                        child: _ChequeDemo(lang: _lang),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays the cards out in 1, 2 or 3 columns depending on the width.
class _Grid extends StatelessWidget {
  const _Grid({required this.children, required this.footer});

  final List<Widget> children;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      child: LayoutBuilder(
        builder: (context, box) {
          final cols = box.maxWidth >= 1000
              ? 3
              : box.maxWidth >= 640
                  ? 2
                  : 1;
          final columns = List.generate(cols, (_) => <Widget>[]);
          for (var i = 0; i < children.length; i++) {
            columns[i % cols].add(children[i]);
          }
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < cols; c++) ...[
                    if (c > 0) const SizedBox(width: 16),
                    Expanded(child: Column(children: columns[c])),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              footer,
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- chrome

class _Hero extends StatelessWidget {
  const _Hero({required this.lang, required this.onLang});

  final WordsLanguage lang;
  final ValueChanged<WordsLanguage> onLang;

  @override
  Widget build(BuildContext context) {
    final fa = lang == WordsLanguage.fa;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 20,
        20,
        24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_green, _deepGreen],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/icon.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Amountly',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            fa ? 'مبلغ، به حروف.' : 'Money, in words.',
            style: const TextStyle(
              color: _amber,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            fa
                ? 'یک ورودی مبلغ برای فلاتر که هنگام تایپ، مبلغ را به حروف '
                    'می‌نویسد و حروف را هم به مبلغ تبدیل می‌کند. همهٔ '
                    'قابلیت‌ها را همین‌جا امتحان کن.'
                : 'A Flutter money input that spells the amount as you type, '
                    'and reads it back from words. Try every feature right '
                    'here.',
            style: const TextStyle(color: Colors.white, height: 1.5),
          ),
          const SizedBox(height: 16),
          SegmentedButton<WordsLanguage>(
            style: SegmentedButton.styleFrom(
              backgroundColor: const Color(0x22FFFFFF),
              foregroundColor: Colors.white,
              selectedBackgroundColor: Colors.white,
              selectedForegroundColor: _deepGreen,
            ),
            segments: const [
              ButtonSegment(value: WordsLanguage.en, label: Text('English')),
              ButtonSegment(value: WordsLanguage.fa, label: Text('فارسی')),
            ],
            selected: {lang},
            onSelectionChanged: (s) => onLang(s.first),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.code,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String code;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F3E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: _green, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _deepGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF55635B),
            ),
          ),
          const SizedBox(height: 14),
          child,
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Material(
              type: MaterialType.transparency,
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    '</> Code',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _green,
                    ),
                  ),
                  children: [
                    _CodeBlock(code: code),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ code block

const _monoFonts = ['SF Mono', 'Menlo', 'Consolas', 'Roboto Mono', 'monospace'];

/// A small code viewer: window dots, a "Dart" label, a copy button and a
/// light Dart syntax highlight. No packages needed.
class _CodeBlock extends StatefulWidget {
  const _CodeBlock({required this.code});

  final String code;

  @override
  State<_CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<_CodeBlock> {
  bool _copied = false;

  static final _token = RegExp(
    r'(//[^\n]*)'
    r"|('(?:[^'\\]|\\.)*')"
    r'|(\b\d+(?:\.\d+)?\b)'
    r'|(\b(?:final|const|var|new|true|false|null|await|async|return)\b)'
    r'|(\b[A-Z][A-Za-z0-9_]*\b)'
    r'|(\b[a-z][A-Za-z0-9_]*)(?=\s*:)'
    r'|(\b[a-z][A-Za-z0-9_]*)(?=\()',
  );

  List<TextSpan> _highlight(String code) {
    const base = TextStyle(color: Color(0xFFE6EDE8));
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in _token.allMatches(code)) {
      if (m.start > last) {
        spans.add(TextSpan(text: code.substring(last, m.start), style: base));
      }
      final Color color;
      if (m.group(1) != null) {
        color = const Color(0xFF7C8F84); // comment
      } else if (m.group(2) != null) {
        color = const Color(0xFFF5C26B); // string
      } else if (m.group(3) != null) {
        color = const Color(0xFFF08D6B); // number
      } else if (m.group(4) != null) {
        color = const Color(0xFFD59BF6); // keyword
      } else if (m.group(5) != null) {
        color = const Color(0xFF6CD9A0); // type / class
      } else if (m.group(6) != null) {
        color = const Color(0xFF8CC8FF); // named argument
      } else {
        color = const Color(0xFFFFE08A); // function call
      }
      spans.add(TextSpan(text: m.group(0), style: TextStyle(color: color)));
      last = m.end;
    }
    if (last < code.length) {
      spans.add(TextSpan(text: code.substring(last), style: base));
    }
    return spans;
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  Widget _dot(Color c) => Container(
        width: 10,
        height: 10,
        margin: const EdgeInsetsDirectional.only(end: 6),
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF111A15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF24362C)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            color: const Color(0xFF18251D),
            child: Row(
              children: [
                _dot(const Color(0xFFFF6B63)),
                _dot(const Color(0xFFFFBD3D)),
                _dot(const Color(0xFF3DD16F)),
                const SizedBox(width: 6),
                const Text(
                  'Dart',
                  style: TextStyle(
                    color: Color(0xFF7C8F84),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _copy,
                  style: TextButton.styleFrom(
                    foregroundColor:
                        _copied ? const Color(0xFF6CD9A0) : Colors.white70,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: const TextStyle(fontSize: 11),
                  ),
                  icon: Icon(
                    _copied ? Icons.check : Icons.copy_rounded,
                    size: 14,
                  ),
                  label: Text(_copied ? 'Copied' : 'Copy'),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(14),
            child: SelectableText.rich(
              TextSpan(
                style: const TextStyle(
                  fontFamilyFallback: _monoFonts,
                  fontSize: 12.5,
                  height: 1.6,
                ),
                children: _highlight(widget.code),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.lang});

  final WordsLanguage lang;

  @override
  Widget build(BuildContext context) {
    final fa = lang == WordsLanguage.fa;
    return Column(
      children: [
        Text(
          fa ? 'ساخته‌شده با Amountly' : 'Built with Amountly',
          style: const TextStyle(
            color: _deepGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SelectableText(
            'pub.dev/packages/amountly\n'
            'github.com/Sureiamdiamond/amountly',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF55635B), fontSize: 12),
          ),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- demos

class _SmartDemo extends StatefulWidget {
  const _SmartDemo({required this.lang});

  final WordsLanguage lang;

  @override
  State<_SmartDemo> createState() => _SmartDemoState();
}

class _SmartDemoState extends State<_SmartDemo> {
  static const _faExamples = [
    'دو میلیون و نیم',
    '25,000,000 ریال',
    '۵۰۰ هزار تومن',
    '2/500/000',
  ];
  static const _enExamples = [
    'two and a half million',
    '1.5m',
    '€1.234,56',
    '99 cents',
  ];

  final _fa = MoneyFieldController(currency: Currency.irt);
  final _en = MoneyFieldController(currency: Currency.usd);
  String? _picked;

  @override
  void initState() {
    super.initState();
    _picked = _enExamples.first;
    _en.readText(_enExamples.first);
    _fa.readText(_faExamples.first);
  }

  @override
  void didUpdateWidget(_SmartDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lang != widget.lang) _picked = null;
  }

  @override
  void dispose() {
    _fa.dispose();
    _en.dispose();
    super.dispose();
  }

  void _try(MoneyFieldController controller, String text) {
    controller
      ..clear()
      ..currency = widget.lang == WordsLanguage.fa ? Currency.irt : Currency.usd
      ..readText(text);
    setState(() => _picked = text);
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.lang == WordsLanguage.fa;
    final controller = fa ? _fa : _en;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoneyWordsField(
          key: ValueKey(fa),
          controller: controller,
          language: widget.lang,
          smartInput: true,
          keyboardType: TextInputType.text,
          onChanged: (_) {
            if (_picked != null) setState(() => _picked = null);
          },
          quickAmounts: const [],
          currencies: fa
              ? const [Currency.irt, Currency.irr, Currency.usd]
              : const [Currency.usd, Currency.eur, Currency.gbp],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final text in fa ? _faExamples : _enExamples)
              ChoiceChip(
                label: Text(text),
                selected: _picked == text,
                showCheckmark: false,
                onSelected: (_) => _try(controller, text),
              ),
          ],
        ),
      ],
    );
  }
}

class _SuggestDemo extends StatefulWidget {
  const _SuggestDemo({required this.lang});

  final WordsLanguage lang;

  @override
  State<_SuggestDemo> createState() => _SuggestDemoState();
}

class _SuggestDemoState extends State<_SuggestDemo> {
  final _fa = MoneyFieldController(currency: Currency.irt);
  final _en = MoneyFieldController(currency: Currency.usd);

  @override
  void dispose() {
    _fa.dispose();
    _en.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.lang == WordsLanguage.fa;
    return MoneyWordsField(
      key: ValueKey(fa),
      controller: fa ? _fa : _en,
      language: widget.lang,
      currencies: [fa ? Currency.irt : Currency.usd],
      showSuggestions: true,
      quickAmounts: const [100000, 500000, 1000000],
      hint: fa ? 'مثلاً ۱۵' : 'e.g. 25',
    );
  }
}

class _BasicDemo extends StatefulWidget {
  const _BasicDemo({required this.lang});

  final WordsLanguage lang;

  @override
  State<_BasicDemo> createState() => _BasicDemoState();
}

class _BasicDemoState extends State<_BasicDemo> {
  final _controller = MoneyFieldController(
    value: const Money(125050, Currency.usd),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MoneyWordsField(controller: _controller, language: widget.lang);
  }
}

class _PersianDemo extends StatefulWidget {
  const _PersianDemo();

  @override
  State<_PersianDemo> createState() => _PersianDemoState();
}

class _PersianDemoState extends State<_PersianDemo> {
  final _controller = MoneyFieldController(
    value: const Money(2350000, Currency.irt),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MoneyWordsField(
        controller: _controller,
        language: WordsLanguage.fa,
      ),
    );
  }
}

// Demo exchange rates, expressed in US dollars per unit. Not live.
const _perUsd = <String, double>{
  'USD': 1,
  'EUR': 1.09,
  'GBP': 1.27,
  'AED': 0.272,
  'TRY': 0.029,
  'JPY': 0.0067,
};

double? _demoRate(Currency from, Currency to) {
  final a = _perUsd[from.code];
  final b = _perUsd[to.code];
  if (a == null || b == null) return null;
  return a / b;
}

class _ConvertDemo extends StatefulWidget {
  const _ConvertDemo({required this.lang});

  final WordsLanguage lang;

  @override
  State<_ConvertDemo> createState() => _ConvertDemoState();
}

class _ConvertDemoState extends State<_ConvertDemo> {
  final _controller = MoneyFieldController(
    value: const Money(100000, Currency.usd),
    exchangeRate: _demoRate,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.lang == WordsLanguage.fa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoneyWordsField(
          controller: _controller,
          language: widget.lang,
          currencies: const [
            Currency.usd,
            Currency.eur,
            Currency.gbp,
            Currency.aed,
            Currency.tryLira,
            Currency.jpy,
          ],
        ),
        const SizedBox(height: 8),
        Text(
          fa
              ? 'تغییر ارز با بالای فیلد، مبلغ را با نرخ آزمایشی تبدیل می‌کند.'
              : 'Change the currency in the field: the amount converts at '
                  'demo rates.',
          style: const TextStyle(fontSize: 12, color: Color(0xFF55635B)),
        ),
      ],
    );
  }
}

class _ValidationDemo extends StatefulWidget {
  const _ValidationDemo({required this.lang});

  final WordsLanguage lang;

  @override
  State<_ValidationDemo> createState() => _ValidationDemoState();
}

class _ValidationDemoState extends State<_ValidationDemo> {
  final _formKey = GlobalKey<FormState>();
  final _controller = MoneyFieldController(currency: Currency.usd);
  String? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.lang == WordsLanguage.fa;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MoneyWordsField(
            controller: _controller,
            language: widget.lang,
            currencies: const [Currency.usd],
            isRequired: true,
            min: Currency.usd.of(10),
            max: Currency.usd.of(5000),
            validator: MoneyValidators.multipleOf(
              500,
              fa ? 'مضرب ۵ دلار وارد کن' : 'Use a multiple of 5',
            ),
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              final ok = _formKey.currentState!.validate();
              setState(
                () => _result = ok
                    ? '✓ ${_controller.money}'
                    : (fa ? 'مبلغ معتبر نیست' : 'Not valid yet'),
              );
            },
            child: Text(fa ? 'بررسی' : 'Validate'),
          ),
          if (_result != null) ...[
            const SizedBox(height: 8),
            Text(
              _result!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: _green,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ApiDemo extends StatefulWidget {
  const _ApiDemo();

  @override
  State<_ApiDemo> createState() => _ApiDemoState();
}

class _ApiDemoState extends State<_ApiDemo> {
  final _controller = MoneyFieldController(
    value: const Money(1250000, Currency.irt),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.rtl,
          child: MoneyWordsField(
            controller: _controller,
            language: WordsLanguage.fa,
          ),
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF14211A),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'POST /transfer\n'
                '${const JsonEncoder.withIndent('  ').convert(_controller.toJson() ?? {})}',
                style: const TextStyle(
                  color: Color(0xFF9BE39B),
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BigDemo extends StatefulWidget {
  const _BigDemo({required this.lang});

  final WordsLanguage lang;

  @override
  State<_BigDemo> createState() => _BigDemoState();
}

class _BigDemoState extends State<_BigDemo> {
  final _controller = MoneyFieldController(
    value: Money.fromBigInt(
      BigInt.parse('1234567890123456789012'),
      Currency.usd,
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoneyWordsField(
          controller: _controller,
          language: widget.lang,
          currencies: const [Currency.usd, Currency.irt],
          maxDigits: 20,
          quickAmounts: const [],
        ),
        const SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => Text(
              'minorBig = ${_controller.minorBig ?? '-'}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF55635B)),
            ),
          ),
        ),
      ],
    );
  }
}

class _PlainDemo extends StatefulWidget {
  const _PlainDemo({required this.lang});

  final WordsLanguage lang;

  @override
  State<_PlainDemo> createState() => _PlainDemoState();
}

class _PlainDemoState extends State<_PlainDemo> {
  final _phone = TextEditingController(text: '۰۹۱۲۳۴۵۶۷۸۹');

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.lang == WordsLanguage.fa;
    const a = Money(1050, Currency.usd);
    const b = Money(250, Currency.usd);
    final total = a + b;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _phone,
          keyboardType: TextInputType.number,
          inputFormatters: const [PersianDigitsInputFormatter()],
          decoration: InputDecoration(
            labelText: fa ? 'شمارهٔ موبایل' : 'Phone number',
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 6),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            'latinText = "${_phone.latinText}"',
            style: const TextStyle(fontSize: 12, color: Color(0xFF55635B)),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F7F3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '$a + $b = $total',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                total.toWords(language: widget.lang),
                style: const TextStyle(color: _deepGreen),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChequeDemo extends StatefulWidget {
  const _ChequeDemo({required this.lang});

  final WordsLanguage lang;

  @override
  State<_ChequeDemo> createState() => _ChequeDemoState();
}

class _ChequeDemoState extends State<_ChequeDemo> {
  final _fa = MoneyFieldController(value: const Money(15000000, Currency.irt));
  final _en = MoneyFieldController(value: const Money(1500000, Currency.usd));

  @override
  void dispose() {
    _fa.dispose();
    _en.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.lang == WordsLanguage.fa;
    final c = fa ? _fa : _en;
    return Directionality(
      textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MoneyWordsField(
            key: ValueKey(fa),
            controller: c,
            language: widget.lang,
            chequeStyle: true,
            showScale: true,
            currencies: [fa ? Currency.irt : Currency.usd],
          ),
          const SizedBox(height: 14),
          ListenableBuilder(
            listenable: c,
            builder: (context, _) {
              final money = c.money;
              if (money == null) return const SizedBox.shrink();
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: MoneyText(
                  money,
                  language: widget.lang,
                  trimZeros: true,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BritishDemo extends StatefulWidget {
  const _BritishDemo();

  @override
  State<_BritishDemo> createState() => _BritishDemoState();
}

class _BritishDemoState extends State<_BritishDemo> {
  final _controller = MoneyFieldController(
    value: const Money(20002, Currency.gbp),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MoneyWordsField(
        controller: _controller,
        language: WordsLanguage.en,
        britishAnd: true,
        currencies: const [Currency.gbp],
      ),
    );
  }
}
