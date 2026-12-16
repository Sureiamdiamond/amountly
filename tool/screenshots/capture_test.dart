// Generates the images in doc/screenshots. Run with:
//   flutter test --update-goldens tool/screenshots/capture_test.dart
// (the "Screenshots" GitHub workflow does this and builds the GIFs).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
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

Widget _card(Key key, Widget field, {bool rtl = false, String? title}) {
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
      find.byKey(key),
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
      find.byKey(key),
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
      find.byKey(key),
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
      find.byKey(key),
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
      find.byKey(key),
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

  /// Captures one frame per step into doc/frames/<prefix>_NN.png.
  Future<void> sequence(
    WidgetTester t,
    String prefix,
    Widget field,
    List<Future<void> Function()> steps, {
    bool rtl = false,
    String? title,
    double height = 420,
  }) async {
    size(t, 400, height);
    final key = GlobalKey();
    await t.pumpWidget(_card(key, field, rtl: rtl, title: title));
    await t.pumpAndSettle();
    for (var i = 0; i < steps.length; i++) {
      await steps[i]();
      await t.pumpAndSettle();
      final n = i.toString().padLeft(2, '0');
      await expectLater(
        find.byKey(key),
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
  }) =>
      sequence(t, prefix, field, growing(t, digits), rtl: rtl, title: title);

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
      height: 480,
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
      height: 520,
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
      const MoneyWordsField(language: WordsLanguage.en),
      title: 'Send money',
    );
  });

  testWidgets('frames persian', (t) async {
    await typing(
      t,
      'fa',
      '14500000',
      const MoneyWordsField(
        language: WordsLanguage.fa,
        initialCurrency: Currency.irt,
      ),
      rtl: true,
      title: 'انتقال وجه',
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
      height: 460,
    );
  });
}
