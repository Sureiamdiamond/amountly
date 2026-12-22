// Generates the images in doc/screenshots. Run with:
//   flutter test --update-goldens tool/screenshots/capture_test.dart
// (the "Screenshots" GitHub workflow does this and builds the GIFs).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Vazirmatn');
  for (final name in ['Regular', 'Bold']) {
    final bytes =
        File('example/assets/fonts/Vazirmatn-$name.ttf').readAsBytesSync();
    loader
        .addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  }
  await loader.load();

  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final iconLoader = FontLoader('MaterialIcons')
        ..addFont(
          Future.value(
            ByteData.view(Uint8List.fromList(icons.readAsBytesSync()).buffer),
          ),
        );
      await iconLoader.load();
    }
  }
}

ThemeData get _theme => ThemeData(
      useMaterial3: true,
      fontFamily: 'Vazirmatn',
      colorSchemeSeed: const Color(0xFF1B6EF3),
    );

Widget _card(
  Key key,
  Widget field, {
  bool rtl = false,
  String? title,
  double? canvas,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: _theme,
    home: Scaffold(
      backgroundColor: const Color(0xFF5B8DEF),
      body: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Align(
          alignment: Alignment.topCenter,
          child: RepaintBoundary(
            key: key,
            child: Container(
              width: 400,
              height: canvas,
              alignment: canvas == null ? null : Alignment.topCenter,
              padding: const EdgeInsets.all(28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3B6FE0), Color(0xFF8E5CF0)],
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) ...[
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    field,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The card at [scale] times its size, so that text stays sharp: GIF frames
/// are 560 px wide, still images 800 px.
Future<ui.Image> _render(GlobalKey key, double scale) =>
    (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
        .toImage(pixelRatio: scale);

const _gifScale = 1.4;
const _imageScale = 2.0;

/// What the user is doing, on a line above the field.
class _Action {
  const _Action(this.icon, this.text);
  const _Action.type(String text) : this(Icons.keyboard_outlined, text);
  const _Action.paste(String text) : this(Icons.content_paste, text);
  const _Action.ask(String text) : this(Icons.help_outline, text);

  final IconData icon;
  final String text;
}

/// A field in a frame of fixed [height], so that all frames are the same size.
Widget _scene(
  Widget field, {
  required ValueNotifier<_Action> action,
  required double height,
}) =>
    SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ValueListenableBuilder(
            valueListenable: action,
            builder: (context, a, _) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFEDF1FD),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(a.icon, size: 17, color: const Color(0xFF3B6FE0)),
                  const SizedBox(width: 8),
                  Text(
                    a.text,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF33415C),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          field,
        ],
      ),
    );

/// A field in a box as high as a [_scene], so that the two GIFs side by side at
/// the top of the README match and the card does not grow while typing.
Widget _steady(Widget field) => SizedBox(
      height: 190,
      child: Align(alignment: Alignment.topCenter, child: field),
    );

void main() {
  setUpAll(_loadFonts);

  void size(WidgetTester t, double w, double h) {
    t.view.physicalSize = Size(w * 3, h * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
  }

  testWidgets('english usd', (t) async {
    size(t, 400, 420);
    final key = GlobalKey();
    await t.pumpWidget(_card(
      key,
      const MoneyWordsField(language: WordsLanguage.en),
      title: 'Send money',
    ));
    await t.enterText(find.byType(TextFormField), '1234567.89');
    await t.pumpAndSettle();
    await expectLater(
      _render(key, _imageScale),
      matchesGoldenFile('../../doc/screenshots/english_usd.png'),
    );
  });

  testWidgets('persian toman', (t) async {
    size(t, 400, 420);
    final key = GlobalKey();
    await t.pumpWidget(_card(
      key,
      const MoneyWordsField(
        language: WordsLanguage.fa,
        initialCurrency: Currency.irt,
      ),
      rtl: true,
      title: 'انتقال وجه',
    ));
    await t.enterText(find.byType(TextFormField), '2350000');
    await t.pumpAndSettle();
    await expectLater(
      _render(key, _imageScale),
      matchesGoldenFile('../../doc/screenshots/persian_toman.png'),
    );
  });

  testWidgets('pound pence', (t) async {
    size(t, 400, 420);
    final key = GlobalKey();
    await t.pumpWidget(_card(
      key,
      const MoneyWordsField(
        language: WordsLanguage.en,
        initialCurrency: Currency.gbp,
        britishAnd: true,
      ),
      title: 'Pay in pounds',
    ));
    await t.enterText(find.byType(TextFormField), '2.02');
    await t.pumpAndSettle();
    await expectLater(
      _render(key, _imageScale),
      matchesGoldenFile('../../doc/screenshots/pound_pence.png'),
    );
  });

  testWidgets('api payload', (t) async {
    size(t, 400, 480);
    final key = GlobalKey();
    final controller = MoneyFieldController(currency: Currency.irt);
    await t.pumpWidget(
      _card(
        key,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MoneyWordsField(
              language: WordsLanguage.fa,
              controller: controller,
            ),
            const SizedBox(height: 16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E2430),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    textDirection: TextDirection.ltr,
                    'POST /transfer\n'
                    '${const JsonEncoder.withIndent('  ').convert(controller.toJson())}',
                    style: const TextStyle(
                      color: Color(0xFF9BE39B),
                      fontFamily: 'Vazirmatn',
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        rtl: true,
        title: 'ارسال به API',
      ),
    );
    await t.enterText(find.byType(TextFormField), '۱۲۵۰۰۰۰');
    await t.pumpAndSettle();
    await expectLater(
      _render(key, _imageScale),
      matchesGoldenFile('../../doc/screenshots/api_payload.png'),
    );
  });

  testWidgets('validation', (t) async {
    size(t, 400, 420);
    final key = GlobalKey();
    await t.pumpWidget(_card(
      key,
      MoneyWordsField(
        language: WordsLanguage.en,
        isRequired: true,
        min: Currency.usd.of(10),
        max: Currency.usd.of(5000),
        autovalidateMode: AutovalidateMode.always,
      ),
      title: 'Transfer limit',
    ));
    await t.enterText(find.byType(TextFormField), '2');
    await t.pumpAndSettle();
    await expectLater(
      _render(key, _imageScale),
      matchesGoldenFile('../../doc/screenshots/validation.png'),
    );
  });

  testWidgets('currency picker', (t) async {
    size(t, 400, 760);
    final key = GlobalKey();
    await t.pumpWidget(_card(
      key,
      const MoneyWordsField(language: WordsLanguage.en),
      title: 'Choose a currency',
    ));
    await t.tap(find.byIcon(Icons.arrow_drop_down));
    await t.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../doc/screenshots/currency_picker.png'),
    );
  });

  /// Captures one frame per step into doc/frames/<prefix>_NN.png. Every frame is
  /// [canvas] high, because a GIF is cut to the size of its first one.
  Future<void> sequence(
    WidgetTester t,
    String prefix,
    Widget field,
    List<Future<void> Function()> steps, {
    bool rtl = false,
    String? title,
    double canvas = 292,
  }) async {
    size(t, 400, 560);
    final key = GlobalKey();
    await t.pumpWidget(
      _card(key, field, rtl: rtl, title: title, canvas: canvas),
    );
    await t.pumpAndSettle();
    for (var i = 0; i < steps.length; i++) {
      await steps[i]();
      await t.pumpAndSettle();

      final n = i.toString().padLeft(2, '0');
      await expectLater(
        _render(key, _gifScale),
        matchesGoldenFile('../../doc/frames/${prefix}_$n.png'),
      );
    }
  }

  Future<void> Function() type(WidgetTester t, String text) =>
      () => t.enterText(find.byType(TextFormField), text);

  List<Future<void> Function()> growing(WidgetTester t, String digits) => [
        for (var i = 0; i <= digits.length; i++)
          type(t, digits.substring(0, i)),
      ];

  Future<void> typing(
    WidgetTester t,
    String prefix,
    String digits,
    Widget field, {
    bool rtl = false,
    String? title,
    double canvas = 272,
  }) =>
      sequence(
        t,
        prefix,
        field,
        growing(t, digits),
        rtl: rtl,
        title: title,
        canvas: canvas,
      );

  double? demoRate(Currency a, Currency b) {
    const perUsd = {'USD': 1.0, 'EUR': 1.09, 'GBP': 1.27, 'AED': 0.272};
    final x = perUsd[a.code];
    final y = perUsd[b.code];
    return (x == null || y == null) ? null : x / y;
  }

  testWidgets('frames currency', (t) async {
    final c = MoneyFieldController(
      value: const Money(100000, Currency.usd),
      exchangeRate: demoRate,
    );
    await sequence(
      t,
      'currency',
      MoneyWordsField(language: WordsLanguage.en, controller: c),
      [
        () async {},
        () async {},
        () async => c.currency = Currency.eur,
        () async {},
        () async => c.currency = Currency.gbp,
        () async {},
        () async => c.currency = Currency.aed,
        () async {},
      ],
      title: 'Switch currency',
    );
  });

  testWidgets('frames validation', (t) async {
    await sequence(
      t,
      'validation',
      MoneyWordsField(
        language: WordsLanguage.en,
        isRequired: true,
        min: Currency.usd.of(10),
        max: Currency.usd.of(5000),
        autovalidateMode: AutovalidateMode.always,
      ),
      [
        type(t, '2'),
        type(t, '25'),
        type(t, '250'),
        type(t, '2500'),
        type(t, '25000'),
        type(t, '250'),
      ],
      title: 'Transfer limit',
    );
  });

  testWidgets('frames api', (t) async {
    final c = MoneyFieldController(currency: Currency.irt);
    await sequence(
      t,
      'api',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MoneyWordsField(language: WordsLanguage.fa, controller: c),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: ListenableBuilder(
              listenable: c,
              builder: (context, _) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2430),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'POST /transfer\n'
                  '${const JsonEncoder.withIndent('  ').convert(c.toJson() ?? {})}',
                  style: const TextStyle(
                    color: Color(0xFF9BE39B),
                    fontFamily: 'Vazirmatn',
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      [
        type(t, '۱۲'),
        type(t, '۱۲۵'),
        type(t, '۱۲۵۰'),
        type(t, '۱۲۵۰۰۰'),
        type(t, '۱۲۵۰۰۰۰'),
      ],
      rtl: true,
      title: 'ارسال به API',
      canvas: 442,
    );
  });

  testWidgets('frames large', (t) async {
    await sequence(
      t,
      'large',
      const MoneyWordsField(language: WordsLanguage.en, maxDigits: 20),
      [
        type(t, '1'),
        type(t, '1234567'),
        type(t, '1234567890123'),
        type(t, '123456789012345678'),
        type(t, '12345678901234567890'),
        type(t, '12345678901234567890'),
      ],
      title: 'maxDigits: 20',
      canvas: 336,
    );
  });

  testWidgets('frames digits', (t) async {
    await typing(
      t,
      'digits',
      '0912345',
      const MoneyWordsField(
        language: WordsLanguage.fa,
        initialCurrency: Currency.irt,
      ),
      rtl: true,
      title: 'ارقام فارسی',
    );
  });

  testWidgets('frames english', (t) async {
    await typing(
      t,
      'en',
      '1250000.75',
      _steady(const MoneyWordsField(language: WordsLanguage.en)),
      title: 'Send money',
      canvas: 330,
    );
  });

  testWidgets('frames persian', (t) async {
    await typing(
      t,
      'fa',
      '14500000',
      _steady(
        const MoneyWordsField(
          language: WordsLanguage.fa,
          initialCurrency: Currency.irt,
        ),
      ),
      rtl: true,
      title: 'انتقال وجه',
      canvas: 330,
    );
  });

  testWidgets('frames cheque', (t) async {
    final c = MoneyFieldController(currency: Currency.irt);
    await sequence(
      t,
      'cheque',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MoneyWordsField(
            language: WordsLanguage.fa,
            controller: c,
            chequeStyle: true,
            showScale: true,
            currencies: const [Currency.irt],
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
                  language: WordsLanguage.fa,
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
      [
        type(t, '۱۵'),
        type(t, '۱۵۰'),
        type(t, '۱۵۰۰'),
        type(t, '۱۵۰۰۰'),
        type(t, '۱۵۰۰۰۰'),
        type(t, '۱٬۵۰۰٬۰۰۰'),
        type(t, '۱۵٬۰۰۰٬۰۰۰'),
      ],
      rtl: true,
      title: 'پرداخت با سبک چک',
      canvas: 350,
    );
  });

  // -------------------------------------------------------- smart input

  Future<void> hold() async {}

  Future<void> leave() async => FocusManager.instance.primaryFocus?.unfocus();

  Future<void> Function() tap(WidgetTester t, String label) =>
      () => t.tap(find.text(label));

  testWidgets('frames smart input, Persian', (t) async {
    final c = MoneyFieldController(currency: Currency.irt);
    final action = ValueNotifier(const _Action.type('با حروف بنویس'));
    Future<void> Function() start(_Action a) => () async {
          c.clear();
          action.value = a;
        };
    await sequence(
      t,
      'smart_fa',
      _scene(
        MoneyWordsField(
          language: WordsLanguage.fa,
          controller: c,
          smartInput: true,
          quickAmounts: const [],
          currencies: const [Currency.irt, Currency.irr],
        ),
        action: action,
        height: 190,
      ),
      [
        type(t, 'دو'),
        type(t, 'دو میلیون'),
        type(t, 'دو میلیون و نیم'),
        hold,
        leave,
        hold,
        start(const _Action.paste('پیست کن: 25,000,000 ریال')),
        hold,
        type(t, '25,000,000 ریال'),
        hold,
        hold,
        start(const _Action.ask('دو معنی دارد؟ می‌پرسد')),
        type(t, 'دو میلیون'),
        type(t, 'دو میلیون و پانصد'),
        hold,
        hold,
        tap(t, '۲,۵۰۰,۰۰۰ تومان'),
        hold,
      ],
      rtl: true,
      title: 'هر جور بنویسی می‌خواند',
      canvas: 330,
    );
  });

  testWidgets('frames smart input, English', (t) async {
    final c = MoneyFieldController(currency: Currency.usd);
    final action = ValueNotifier(const _Action.type('Type words'));
    Future<void> Function() start(_Action a) => () async {
          c
            ..clear()
            ..currency = Currency.usd;
          action.value = a;
        };
    await sequence(
      t,
      'smart_en',
      _scene(
        MoneyWordsField(
          language: WordsLanguage.en,
          controller: c,
          smartInput: true,
          quickAmounts: const [],
        ),
        action: action,
        height: 190,
      ),
      [
        type(t, 'two'),
        type(t, 'two and a half'),
        type(t, 'two and a half million'),
        hold,
        leave,
        hold,
        start(const _Action.type('Or a short form')),
        type(t, '1.5'),
        type(t, '1.5m'),
        hold,
        leave,
        hold,
        start(const _Action.paste('Paste €1.234,56')),
        hold,
        type(t, '€1.234,56'),
        hold,
        hold,
        start(const _Action.ask('Two meanings? It asks')),
        type(t, '12.500'),
        hold,
        hold,
        tap(t, '12,500 USD'),
        hold,
      ],
      title: 'Write it your way',
      canvas: 330,
    );
  });

  Future<void> suggest(
    WidgetTester t,
    String prefix,
    List<Future<void> Function()> Function(MoneyFieldController c) steps, {
    required Currency currency,
    required String title,
  }) async {
    final fa = currency == Currency.irt;
    final c = MoneyFieldController(currency: currency);
    await sequence(
      t,
      prefix,
      SizedBox(
        height: 136,
        child: MoneyWordsField(
          language: fa ? WordsLanguage.fa : WordsLanguage.en,
          controller: c,
          currencies: [currency],
          showSuggestions: true,
          quickAmounts: fa ? null : const [100000, 500000, 1000000],
        ),
      ),
      steps(c),
      rtl: fa,
      title: title,
      canvas: 274,
    );
  }

  testWidgets('frames suggestions, Persian', (t) async {
    await suggest(
      t,
      'suggest_fa',
      (c) => [
        type(t, '1'),
        type(t, '15'),
        hold,
        hold,
        tap(t, '۱٫۵ میلیون'),
        hold,
        hold,
        () async => c.clear(),
        type(t, '3'),
        hold,
        tap(t, '۳۰۰ هزار'),
        hold,
      ],
      currency: Currency.irt,
      title: 'پیشنهاد هنگام تایپ',
    );
  });

  testWidgets('frames suggestions, English', (t) async {
    await suggest(
      t,
      'suggest_en',
      (c) => [
        type(t, '2'),
        type(t, '25'),
        hold,
        hold,
        tap(t, '250K'),
        hold,
        hold,
        () async => c.clear(),
        type(t, '1'),
        hold,
        tap(t, '1M'),
        hold,
      ],
      currency: Currency.usd,
      title: 'Loan amount',
    );
  });

  Future<void> still(
    WidgetTester t,
    String name,
    Widget field,
    String text, {
    required String title,
    bool rtl = false,
  }) async {
    size(t, 400, 420);
    final key = GlobalKey();
    await t.pumpWidget(_card(key, field, rtl: rtl, title: title));
    await t.enterText(find.byType(TextFormField), text);
    await t.pumpAndSettle();
    await expectLater(
      _render(key, _imageScale),
      matchesGoldenFile('../../doc/screenshots/$name.png'),
    );
  }

  testWidgets('smart input: words', (t) async {
    await still(
      t,
      'smart_words',
      const MoneyWordsField(
        language: WordsLanguage.fa,
        initialCurrency: Currency.irt,
        smartInput: true,
      ),
      'دو میلیون و نیم',
      title: 'با حروف بنویس',
      rtl: true,
    );
  });

  testWidgets('smart input: paste', (t) async {
    await still(
      t,
      'smart_paste',
      const MoneyWordsField(
        language: WordsLanguage.fa,
        initialCurrency: Currency.irt,
        smartInput: true,
        quickAmounts: [],
      ),
      '25,000,000 ریال',
      title: 'پیست از پیامک بانک',
      rtl: true,
    );
  });

  testWidgets('smart input: two meanings', (t) async {
    await still(
      t,
      'smart_ask',
      const MoneyWordsField(
        language: WordsLanguage.en,
        smartInput: true,
        quickAmounts: [],
      ),
      '12.500',
      title: 'Two meanings? It asks',
    );
  });
}
