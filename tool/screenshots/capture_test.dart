// Generates the images in doc/screenshots. Run with:
//   flutter test --update-goldens tool/screenshots/capture_test.dart
// (the "Screenshots" GitHub workflow does this and builds the GIFs).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_words_field/money_words_field.dart';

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

  Future<void> typing(
    WidgetTester t,
    String prefix,
    String digits,
    Widget field, {
    bool rtl = false,
    String? title,
  }) async {
    size(t, 400, 420);
    final key = GlobalKey();
    await t.pumpWidget(_card(key, field, rtl: rtl, title: title));
    await t.pumpAndSettle();
    for (var i = 0; i <= digits.length; i++) {
      await t.enterText(find.byType(TextFormField), digits.substring(0, i));
      await t.pumpAndSettle();
      final n = i.toString().padLeft(2, '0');
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('../../doc/frames/${prefix}_$n.png'),
      );
    }
  }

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
}
