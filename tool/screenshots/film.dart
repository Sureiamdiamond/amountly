import 'dart:io';

import 'package:amountly/amountly.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The colours of the banner and the live demo.
const green = Color(0xFF14804A);
const ink = Color(0xFF0B4A2C);
const mint = Color(0xFFE2F3E9);

/// Films [scene] twice: `<name>_en` and `<name>_fa`.
void film(
  String name,
  String title,
  String titleFa,
  Future<void> Function(Film f) scene,
) {
  for (final fa in [false, true]) {
    final take = '${name}_${fa ? 'fa' : 'en'}';
    testWidgets(take, (t) async {
      debugDisableShadows = false; // tests draw them as hard edges
      EditableText.debugDeterministicCursor = true; // no blinking
      await scene(Film(t, take, title: fa ? titleFa : title, fa: fa));
      EditableText.debugDeterministicCursor = false;
      debugDisableShadows = true;
    });
  }
}

/// One GIF: a small app on a card, filmed frame by frame.
///
/// Every film is 400 x 300 (560 x 420 pixels in the GIF), so they line up in
/// the README. A frame is written to
/// `doc/frames/<name>-<number>-<hundredths of a second>.png`, and
/// `make_gifs.sh` turns the frames into a GIF.
class Film {
  Film(this.t, this.name, {required this.title, this.fa = false});

  final WidgetTester t;
  final String name;

  /// The headline on the card.
  final String title;

  /// Whether the film is in Persian, from right to left.
  final bool fa;

  WordsLanguage get language => fa ? WordsLanguage.fa : WordsLanguage.en;
  Currency get currency => fa ? Currency.irt : Currency.usd;

  /// [en] or [persian], whichever this film is in.
  T say<T>(T en, T persian) => fa ? persian : en;

  final _screen = GlobalKey();
  final _finger = ValueNotifier<Offset?>(null);
  final _note = ValueNotifier<(IconData, String)?>(null);
  var _frames = 0;

  /// Puts [child] on the card.
  Future<void> open(Widget child) async {
    t.view.physicalSize = const Size(400, 300) * 3;
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RepaintBoundary(
        key: _screen,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(children: [_app(child), _fingertip()]),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Widget _app(Widget child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(fontFamily: 'Vazirmatn', colorSchemeSeed: green),
        // A sheet takes a share of the screen height, and this one is tiny.
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(size: const Size(400, 450)),
          child: app!,
        ),
        home: Scaffold(
          resizeToAvoidBottomInset: false,
          body: Directionality(
            textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFCDE8D8), Color(0xFFE9F4ED)],
                ),
              ),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F0B4A2C),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ValueListenableBuilder(
                      valueListenable: _note,
                      builder: (context, note, _) =>
                          note == null ? const SizedBox() : _pill(note),
                    ),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _pill((IconData, String) note) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(note.$1, size: 17, color: green),
            const SizedBox(width: 8),
            Text(note.$2, style: const TextStyle(fontSize: 13.5, color: ink)),
          ],
        ),
      );

  Widget _fingertip() => ValueListenableBuilder(
        valueListenable: _finger,
        builder: (context, at, _) => at == null
            ? const SizedBox()
            : Positioned(
                left: at.dx - 17,
                top: at.dy - 17,
                child: IgnorePointer(
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0x590B4A2C),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
      );

  /// Shows a line above the field that says what happens.
  void note(IconData icon, String text) => _note.value = (icon, text);

  /// Keeps the screen as it is for [ms] milliseconds.
  Future<void> hold(int ms) async {
    await t.pumpAndSettle();
    final number = '${_frames++}'.padLeft(3, '0');
    await expectLater(
      (_screen.currentContext!.findRenderObject()! as RenderRepaintBoundary)
          .toImage(pixelRatio: 1.4),
      matchesGoldenFile('../../doc/frames/$name-$number-${ms ~/ 10}.png'),
    );
  }

  /// Types [text] key by key, after what stands in the field [after].
  Future<void> type(
    String text, {
    String after = '',
    int pace = 90,
    int then = 1200,
  }) async {
    for (var i = 1; i <= text.length; i++) {
      await t.enterText(
        find.byType(EditableText).last,
        after + text.substring(0, i),
      );
      await hold(i < text.length ? pace : then);
    }
  }

  /// Puts [text] into the field at once.
  Future<void> paste(String text, {int then = 1800}) async {
    await t.enterText(find.byType(EditableText).last, text);
    await hold(then);
  }

  EditableTextState get _field =>
      t.state<EditableTextState>(find.byType(EditableText).last);

  /// Taps between the characters of the field, [at] characters from its start.
  Future<void> putCaret(int at, {int then = 900}) async {
    final caret = _field.renderEditable
        .getLocalRectForCaret(TextPosition(offset: at))
        .center;
    _finger.value = _field.renderEditable.localToGlobal(caret);
    await hold(450);
    await t.showKeyboard(find.byType(EditableText).last);
    _field.widget.controller.selection = TextSelection.collapsed(offset: at);
    _finger.value = null;
    await hold(then);
  }

  /// Types [key] where the caret is.
  Future<void> insert(String key, {int then = 550}) async {
    final was = _field.textEditingValue;
    final at = was.selection.start;
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: was.text.replaceRange(at, at, key),
        selection: TextSelection.collapsed(offset: at + key.length),
      ),
    );
    await hold(then);
  }

  /// Deletes the character before the caret.
  Future<void> backspace({int then = 550}) async {
    final was = _field.textEditingValue;
    final at = was.selection.start;
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: was.text.replaceRange(at - 1, at, ''),
        selection: TextSelection.collapsed(offset: at - 1),
      ),
    );
    await hold(then);
  }

  /// Taps on [target], with a fingertip to be seen.
  Future<void> tap(Finder target, {int then = 1000}) async {
    _finger.value = t.getCenter(target);
    await hold(420);
    await t.tap(target);
    _finger.value = null;
    await hold(then);
  }

  /// Leaves the field.
  Future<void> leave({int then = 1500}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await hold(then);
  }
}

/// Loads the fonts of the pictures: tests only have boxes for letters.
Future<void> loadFonts() async {
  Future<void> load(String family, List<String> files) {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File(file).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    return loader.load();
  }

  await load('Vazirmatn', [
    'example/assets/fonts/Vazirmatn-Regular.ttf',
    'example/assets/fonts/Vazirmatn-Bold.ttf',
  ]);
  await load('MaterialIcons', [
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
        'material_fonts/MaterialIcons-Regular.otf',
  ]);
}
