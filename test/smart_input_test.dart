// ignore_for_file: deprecated_member_use
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

const irt = Currency.irt;
const usd = Currency.usd;
const eur = Currency.eur;

Widget _app(Widget child) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

EditableTextState _editable(WidgetTester t) =>
    t.state<EditableTextState>(find.byType(EditableText).first);

String _shown(WidgetTester t) => _editable(t).textEditingValue.text;

/// Types [text] key by key at the end of whatever the field shows.
Future<void> _type(WidgetTester t, String text) async {
  _editable(t).requestKeyboard();
  await t.pump();
  for (final key in text.characters) {
    final next = _shown(t) + key;
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      ),
    );
    await t.pump();
  }
}

Future<void> _backspace(WidgetTester t, int times) async {
  for (var i = 0; i < times; i++) {
    final now = _shown(t);
    final next = now.substring(0, now.length - 1);
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      ),
    );
    await t.pump();
  }
}

Future<void> _paste(WidgetTester t, String text) async {
  _editable(t).requestKeyboard();
  await t.pump();
  t.testTextInput.enterText(text);
  await t.pump();
}

Future<void> _leave(WidgetTester t) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pump();
}

void main() {
  late MoneyFieldController c;

  Future<void> pumpField(
    WidgetTester t, {
    Currency currency = irt,
    WordsLanguage language = WordsLanguage.fa,
    List<Currency> currencies = Currency.common,
    bool smartInput = true,
    bool showSuggestions = false,
    List<int>? quickAmounts,
    int maxDigits = 12,
    Money? min,
    Money? max,
    ExchangeRate? rate,
    ValueChanged<Money?>? onChanged,
    ValueChanged<Money?>? onSubmitted,
    bool showWords = true,
  }) async {
    c = MoneyFieldController(currency: currency, exchangeRate: rate);
    addTearDown(c.dispose);
    await t.pumpWidget(
      _app(
        MoneyWordsField(
          controller: c,
          language: language,
          currencies: currencies,
          smartInput: smartInput,
          showSuggestions: showSuggestions,
          quickAmounts: quickAmounts,
          maxDigits: maxDigits,
          min: min,
          max: max,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          showWords: showWords,
        ),
      ),
    );
  }

  group('typing words', () {
    testWidgets('shows the number, then becomes the number', (t) async {
      final changes = <Money?>[];
      await pumpField(t, onChanged: changes.add);
      await _type(t, 'دو میلیون و نیم');

      expect(_shown(t), 'دو میلیون و نیم');
      expect(find.text('= ۲,۵۰۰,۰۰۰ تومان'), findsOneWidget);
      expect(c.money, const Money(2500000, irt));
      expect(changes.last, const Money(2500000, irt));

      await _leave(t);
      expect(_shown(t), '۲,۵۰۰,۰۰۰');
      expect(find.text('= ۲,۵۰۰,۰۰۰ تومان'), findsNothing);
      expect(find.text('دو میلیون و پانصد هزار تومان'), findsOneWidget);
      expect(c.money, const Money(2500000, irt));
    });

    testWidgets('short forms and English words', (t) async {
      await pumpField(t, currency: usd, language: WordsLanguage.en);
      await _type(t, '1.5m');
      expect(_shown(t), '1.5m');
      expect(find.text('= 1,500,000 USD'), findsOneWidget);
      await _leave(t);
      expect(_shown(t), '1,500,000');

      await _paste(t, '');
      await _type(t, 'twelve dollars and five cents');
      expect(find.text('= 12.05 USD'), findsOneWidget);
      await _leave(t);
      expect(_shown(t), '12.05');
    });

    testWidgets('a point or comma before a scale word survives', (t) async {
      for (final point in ['.', '٫', '/', ',']) {
        final text = '2${point}5 میلیون';
        await pumpField(t);
        await _type(t, text);
        expect(c.money, const Money(2500000, irt), reason: text);
        await _paste(t, '');
      }
    });

    testWidgets('a fraction Toman cannot hold is not cut off', (t) async {
      await pumpField(t);
      await _type(t, '12.5');
      expect(_shown(t), '۱۲.۵');
      expect(c.money, isNull);
      await _leave(t);
      expect(find.textContaining('خوانده نشد'), findsOneWidget);
    });

    testWidgets('typing and pasting read the same', (t) async {
      for (final text in [
        '1.234.567,89',
        '1 234 567.89',
        "1'234'567.89",
        '1,234,567.89',
        '1234567.89',
        '1.234.567,89 \$',
      ]) {
        await pumpField(t, currency: usd, language: WordsLanguage.en);
        await _type(t, text);
        expect(c.money, const Money(123456789, usd), reason: text);
        await _leave(t);
        expect(_shown(t), '1,234,567.89', reason: text);
        await _paste(t, '');
        await _paste(t, text);
        expect(_shown(t), '1,234,567.89', reason: text);
      }
      await _paste(t, '');
      await _type(t, '12.500');
      expect(find.text('12,500 USD'), findsOneWidget);
      await _backspace(t, 1);
      expect(find.text('12,500 USD'), findsNothing);
      expect(c.money, usd.of(12.5));
    });

    testWidgets('digits group again once the words are gone', (t) async {
      await pumpField(t);
      await _type(t, '2500000 تو');
      expect(_shown(t), '۲,۵۰۰,۰۰۰ تو');
      expect(c.money, isNull);
      expect(find.text('…'), findsOneWidget);
      await _backspace(t, 3);
      expect(_shown(t), '۲,۵۰۰,۰۰۰');
      expect(c.money, const Money(2500000, irt));
      await _type(t, '0');
      expect(_shown(t), '۲۵,۰۰۰,۰۰۰');
    });

    testWidgets('a space at the end changes nothing', (t) async {
      await pumpField(t, currency: usd, language: WordsLanguage.en);
      await _type(t, '100 ');
      expect(find.text('= 100 USD'), findsOneWidget);
      await _backspace(t, 1);
      expect(find.text('= 100 USD'), findsNothing);
      expect(find.text('one hundred dollars'), findsOneWidget);
      await _type(t, ' ');
      await _leave(t);
      expect(_shown(t), '100');
      expect(find.text('one hundred dollars'), findsOneWidget);
    });

    testWidgets('turning it off keeps the amount', (t) async {
      Widget field({required bool smart}) => _app(
            MoneyWordsField(
              initialCurrency: irt,
              language: WordsLanguage.fa,
              smartInput: smart,
            ),
          );
      await t.pumpWidget(field(smart: true));
      await _type(t, 'سه هزار');
      await t.pumpWidget(field(smart: false));
      expect(_shown(t), '۳,۰۰۰');
    });

    testWidgets('the parent may rebuild on every change', (t) async {
      c = MoneyFieldController(currency: irt);
      addTearDown(c.dispose);
      await t.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                MoneyWordsField(
                  controller: c,
                  language: WordsLanguage.fa,
                  smartInput: true,
                  onChanged: (_) => setState(() {}),
                ),
                Text('value: ${c.money}'),
              ],
            ),
          ),
        ),
      );
      await _type(t, 'سه میلیون و دویست هزار');
      expect(_shown(t), 'سه میلیون و دویست هزار');
      expect(find.text('value: 3,200,000 IRT'), findsOneWidget);
    });

    testWidgets('Tab leaves the text, even for the currency button', (
      t,
    ) async {
      await pumpField(t);
      await _type(t, 'نیم میلیون');
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(_editable(t).widget.focusNode.hasFocus, isFalse);
      expect(_shown(t), '۵۰۰,۰۰۰');
    });

    testWidgets('a focus node may come and go', (t) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      for (final given in [null, node, null]) {
        await t.pumpWidget(
          _app(
            MoneyWordsField(
              initialCurrency: irt,
              language: WordsLanguage.fa,
              smartInput: true,
              focusNode: given,
            ),
          ),
        );
        await _type(t, 'هزار');
        expect(node.hasFocus, given != null);
        await _leave(t);
        expect(_shown(t), '۱,۰۰۰');
        await _paste(t, '');
      }
    });

    testWidgets('done submits the amount', (t) async {
      final submitted = <Money?>[];
      await pumpField(t, onSubmitted: submitted.add);
      await _type(t, 'نیم میلیون');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      expect(submitted, [const Money(500000, irt)]);
      expect(_shown(t), '۵۰۰,۰۰۰');
    });

    testWidgets('works without the words line', (t) async {
      await pumpField(t, showWords: false);
      await _type(t, 'هزار');
      expect(find.text('= ۱,۰۰۰ تومان'), findsOneWidget);
    });

    testWidgets('leaves an unfinished composition alone', (t) async {
      await pumpField(t, currency: usd, language: WordsLanguage.en);
      await t.showKeyboard(find.byType(TextFormField));
      t.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '2 million',
          selection: TextSelection.collapsed(offset: 9),
          composing: TextRange(start: 2, end: 9),
        ),
      );
      await t.pump();
      expect(_shown(t), '2 million');
      expect(
        _editable(t).textEditingValue.composing,
        const TextRange(start: 2, end: 9),
      );
      expect(c.money, usd.of(2000000));
    });
  });

  group('pasting', () {
    testWidgets('Rial into a Toman field converts and says so', (t) async {
      await pumpField(t);
      await _paste(t, '25,000,000 ریال');
      expect(_shown(t), '۲,۵۰۰,۰۰۰');
      expect(c.money, const Money(2500000, irt));
      expect(c.convertedFrom, const Money(25000000, Currency.irr));
      expect(
        find.text('۲۵,۰۰۰,۰۰۰ ریال = ۲,۵۰۰,۰۰۰ تومان'),
        findsOneWidget,
      );
      // The next change makes the note untrue.
      await _type(t, '0');
      expect(c.convertedFrom, isNull);
      expect(find.textContaining('ریال'), findsNothing);
    });

    testWidgets('an odd Rial is not hidden', (t) async {
      await pumpField(t);
      await _paste(t, '1,234,567 ریال');
      expect(find.text('۱,۲۳۴,۵۶۷ ریال ≈ ۱۲۳,۴۵۶ تومان'), findsOneWidget);
    });

    testWidgets('messages, foreign separators, words', (t) async {
      final cases = {
        '۲ میلیون و ۵۰۰ هزار تومان': '۲,۵۰۰,۰۰۰',
        'مبلغ:\n1.250.000 تومان': '۱,۲۵۰,۰۰۰',
        '2/500/000': '۲,۵۰۰,۰۰۰',
        '1 250 000': '۱,۲۵۰,۰۰۰',
        '۱٬۲۵۰٬۰۰۰': '۱,۲۵۰,۰۰۰',
        '1250000': '۱,۲۵۰,۰۰۰',
      };
      for (final e in cases.entries) {
        await pumpField(t);
        await _paste(t, e.key);
        expect(_shown(t), e.value, reason: e.key);
      }
    });

    testWidgets('replaces a selected amount', (t) async {
      await pumpField(t);
      await _type(t, '25000');
      await t.showKeyboard(find.byType(TextFormField));
      final all = _shown(t);
      _editable(t).updateEditingValue(
        TextEditingValue(
          text: all,
          selection: TextSelection(baseOffset: 0, extentOffset: all.length),
        ),
      );
      await t.pump();
      // Shares its first digits with what it replaces.
      t.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '۲۵,000,000 ریال',
          selection: TextSelection.collapsed(offset: 15),
        ),
      );
      await t.pump();
      expect(_shown(t), '۲,۵۰۰,۰۰۰');
    });

    testWidgets('words without digits wait: more may follow', (t) async {
      await pumpField(t);
      await _paste(t, 'دو میلیون');
      expect(_shown(t), 'دو میلیون');
      await _type(t, ' و سیصد هزار');
      expect(c.money, const Money(2300000, irt));
    });
  });

  group('two meanings', () {
    testWidgets('are both offered', (t) async {
      await pumpField(t);
      await _type(t, 'دو میلیون و پانصد');
      expect(c.money, isNull);
      expect(find.text('کدام مبلغ منظورتان است؟'), findsOneWidget);
      await t.tap(find.text('۲,۵۰۰,۰۰۰ تومان'));
      await t.pump();
      expect(c.money, const Money(2500000, irt));
      expect(_shown(t), '۲,۵۰۰,۰۰۰');
      expect(find.text('کدام مبلغ منظورتان است؟'), findsNothing);
    });

    testWidgets('are an error until one is chosen', (t) async {
      final form = GlobalKey<FormState>();
      c = MoneyFieldController(currency: usd);
      addTearDown(c.dispose);
      await t.pumpWidget(
        _app(
          Form(
            key: form,
            child: MoneyWordsField(
              controller: c,
              language: WordsLanguage.en,
              smartInput: true,
            ),
          ),
        ),
      );
      await _paste(t, '12.500');
      expect(form.currentState!.validate(), isFalse);
      await _leave(t);
      await t.pump();
      // Asked once, not twice.
      expect(find.text('Which amount did you mean?'), findsOneWidget);
      await t.tap(find.text('12,500 USD'));
      await t.pump();
      expect(_shown(t), '12,500');
      expect(c.money, usd.of(12500));
      expect(form.currentState!.validate(), isTrue);
    });

    testWidgets('picking the currency can settle it', (t) async {
      await pumpField(t, currency: usd, language: WordsLanguage.en);
      await _type(t, '500 dinars');
      expect(find.text('500 KWD'), findsOneWidget);
      expect(find.text('500 IQD'), findsOneWidget);
      c.currency = Currency.iqd;
      await t.pump();
      expect(c.money, Currency.iqd.of(500));
      expect(_shown(t), '500 dinars');
      await _leave(t);
      expect(_shown(t), '500');
    });

    testWidgets('so can the picker, after leaving the text for it', (t) async {
      await pumpField(t, currency: usd, language: WordsLanguage.en);
      await _type(t, '500 dinars');
      await t.tap(find.byIcon(Icons.arrow_drop_down));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, 'iraq');
      await t.pump();
      await t.tap(find.text('Iraqi dinar'));
      await t.pumpAndSettle();
      await _leave(t);
      expect(c.money, Currency.iqd.of(500));
      expect(_shown(t), '500');
      expect(find.text('Which amount did you mean?'), findsNothing);
    });

    testWidgets('a mouse click on an answer counts', (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await pumpField(t);
      await _type(t, 'سه میلیون و دویست');
      await t.tap(
        find.text('۳,۲۰۰,۰۰۰ تومان'),
        kind: PointerDeviceKind.mouse,
      );
      await t.pump();
      debugDefaultTargetPlatformOverride = null;
      expect(c.money, const Money(3200000, irt));
    });
  });

  group('text that is not an amount', () {
    testWidgets('is an error, never a value', (t) async {
      final form = GlobalKey<FormState>();
      c = MoneyFieldController(currency: irt);
      addTearDown(c.dispose);
      await t.pumpWidget(
        _app(
          Form(
            key: form,
            child: MoneyWordsField(
              controller: c,
              language: WordsLanguage.fa,
              smartInput: true,
            ),
          ),
        ),
      );
      await _type(t, 'دو میلیارد و چند');
      expect(c.money, isNull);
      expect(find.text('…'), findsOneWidget);
      // Not required, but the text must not be dropped in silence.
      expect(form.currentState!.validate(), isFalse);
      await _leave(t);
      await t.pump();
      expect(_shown(t), 'دو میلیارد و چند');
      expect(
        find.text('این مبلغ خوانده نشد. مثلاً بنویسید ۲٫۵ میلیون'),
        findsOneWidget,
      );
    });

    testWidgets('shows its error without a Form, until it is edited', (
      t,
    ) async {
      await pumpField(t, currency: usd, language: WordsLanguage.en);
      const error = "Couldn't read this amount. Try 2.5 million";
      await _paste(t, '6037-9912-3456-7890');
      expect(c.money, isNull);
      expect(find.text(error), findsNothing);
      await _leave(t);
      expect(find.text(error), findsOneWidget);
      await _type(t, '1');
      expect(find.text(error), findsNothing);
    });

    testWidgets('autovalidation waits for the end of the word', (t) async {
      final form = GlobalKey<FormState>();
      await t.pumpWidget(
        _app(
          Form(
            key: form,
            child: const MoneyWordsField(
              language: WordsLanguage.en,
              smartInput: true,
              isRequired: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
          ),
        ),
      );
      final error = find.textContaining("Couldn't read");
      for (final part in ['tw', 'o mil', 'lio']) {
        await _type(t, part);
        expect(error, findsNothing, reason: part);
      }
      // Pressing the submit button is another matter, and it stays.
      expect(form.currentState!.validate(), isFalse);
      await t.pump();
      expect(error, findsOneWidget);
      await t.pump();
      expect(error, findsOneWidget);
      await _type(t, 'n');
      expect(error, findsNothing);
      expect(form.currentState!.validate(), isTrue);

      await _type(t, 'x');
      expect(error, findsNothing);
      await _leave(t);
      await t.pump();
      expect(error, findsOneWidget);
    });

    testWidgets('clear() removes it', (t) async {
      await pumpField(t);
      await _type(t, 'سلام');
      c.clear();
      await t.pump();
      expect(_shown(t), '');
      await _leave(t);
      expect(find.textContaining('خوانده نشد'), findsNothing);
    });

    testWidgets('a negative or too long amount does not fit', (t) async {
      await pumpField(t, maxDigits: 6);
      await _type(t, 'منفی دو هزار');
      expect(c.money, isNull);
      await _paste(t, '');
      await _type(t, 'دو میلیون');
      expect(c.money, isNull);
      await _paste(t, '');
      await _type(t, 'دویست هزار');
      expect(c.money, const Money(200000, irt));
    });

    testWidgets('min and max still apply', (t) async {
      final form = GlobalKey<FormState>();
      await t.pumpWidget(
        _app(
          Form(
            key: form,
            child: const MoneyWordsField(
              initialCurrency: irt,
              language: WordsLanguage.fa,
              smartInput: true,
              max: Money(1000000, irt),
            ),
          ),
        ),
      );
      await _type(t, 'دو میلیون');
      expect(form.currentState!.validate(), isFalse);
      await t.pump();
      expect(find.textContaining('حداکثر مبلغ مجاز'), findsOneWidget);
    });
  });

  group('another currency', () {
    testWidgets('is switched to, and back when it is deleted', (t) async {
      await pumpField(t, currency: usd, language: WordsLanguage.en);
      await _type(t, '100 eur');
      expect(c.money, eur.of(100));
      expect(_shown(t), '100 eur');
      await _type(t, 'os');
      expect(c.money, eur.of(100));
      await _backspace(t, 6);
      expect(_shown(t), '100');
      expect(c.money, usd.of(100));
      await _type(t, ' eur');
      await _leave(t);
      expect(_shown(t), '100');
      expect(c.money, eur.of(100));
      expect(find.text('one hundred euros'), findsOneWidget);
    });

    testWidgets('deleting everything goes back too', (t) async {
      await pumpField(t, currency: usd, language: WordsLanguage.en);
      await _type(t, '€5');
      expect(c.currency, eur);
      await _backspace(t, 2);
      expect(c.currency, usd);
      expect(c.money, isNull);
    });

    testWidgets('that is not offered is converted or refused', (t) async {
      await pumpField(
        t,
        currency: usd,
        language: WordsLanguage.en,
        currencies: const [usd],
      );
      await _paste(t, '€100');
      expect(c.money, isNull);

      await pumpField(
        t,
        currency: usd,
        language: WordsLanguage.en,
        currencies: const [usd],
        rate: (a, b) => a == eur ? 1.1 : null,
      );
      await _paste(t, '€100');
      expect(c.money, usd.of(110));
      expect(_shown(t), '110');
      expect(find.text('100 EUR ≈ 110 USD'), findsOneWidget);
    });
  });

  group('changes from outside', () {
    testWidgets('replace the text', (t) async {
      await pumpField(t);
      await _type(t, 'دو میلیون');
      c.money = const Money(5000, irt);
      await t.pump();
      expect(_shown(t), '۵,۰۰۰');
      expect(find.text('پنج هزار تومان'), findsOneWidget);
    });

    testWidgets('quick chips add to what was read', (t) async {
      await pumpField(t);
      await _type(t, 'دو میلیون');
      await t.tap(find.text('+۱۰۰ هزار'));
      await t.pump();
      expect(c.money, const Money(2100000, irt));
      expect(_shown(t), '۲,۱۰۰,۰۰۰');
    });

    testWidgets('may come from onChanged itself', (t) async {
      await pumpField(
        t,
        onChanged: (m) {
          if (m != null && m > const Money(1000000, irt)) {
            c.money = const Money(1000000, irt);
          }
        },
      );
      await _type(t, 'دو میلیون');
      expect(c.money, const Money(1000000, irt));
      expect(_shown(t), '۱,۰۰۰,۰۰۰');
    });

    testWidgets('readText: speech, messages, the clipboard', (t) async {
      await pumpField(t);
      expect(c.readText('دو میلیون و نیم'), isTrue);
      await t.pump();
      expect(_shown(t), '۲,۵۰۰,۰۰۰');
      expect(c.readText('مبلغ ۲۵٬۰۰۰٬۰۰۰ ریال'), isTrue);
      await t.pump();
      expect(find.textContaining('ریال = '), findsOneWidget);
      // Unclear or unreadable: nothing changes.
      expect(c.readText('دو میلیون و پانصد'), isFalse);
      expect(c.readText('سلام'), isFalse);
      expect(c.money, const Money(2500000, irt));
      expect(c.readText('€50', currencies: const [irt]), isFalse);
      expect(c.readText('€50'), isTrue);
      expect(c.money, eur.of(50));
    });
  });

  group('off by default', () {
    testWidgets('letters are dropped as before', (t) async {
      await pumpField(t, smartInput: false);
      await _paste(t, '2 میلیون');
      expect(_shown(t), '۲');
      expect(c.money, const Money(2, irt));
    });

    testWidgets('and plain typing is the same with and without', (t) async {
      final random = Random(3);
      for (final currency in [usd, irt, Currency.kwd]) {
        for (var n = 0; n < 12; n++) {
          final keys = [
            for (var k = 0; k < 9; k++)
              random.nextInt(8) == 0 && currency.decimals > 0
                  ? '.'
                  : '${random.nextInt(10)}',
          ].join();
          // A second point, or more decimals than the currency has, is text
          // to smart input.
          final point = keys.indexOf('.');
          var typed = keys;
          if (point >= 0) {
            final rest = keys.substring(point + 1).replaceAll('.', '');
            typed = keys.substring(0, point + 1) +
                rest.substring(0, min(rest.length, currency.decimals));
          }
          final results = <String>[];
          for (final smart in [true, false]) {
            await pumpField(t, currency: currency, smartInput: smart);
            await _type(t, typed);
            results.add('${_shown(t)} ${c.money}');
            await _paste(t, '');
          }
          expect(results.first, results.last, reason: typed);
        }
      }
    });
  });

  group('suggestions', () {
    List<String> chips(WidgetTester t) => [
          for (final chip in t.widgetList<ActionChip>(find.byType(ActionChip)))
            (chip.label as Text).data!,
        ];

    testWidgets('follow the digits and give way to the choice', (t) async {
      await pumpField(t, showSuggestions: true, smartInput: false);
      expect(chips(t), ['+۱۰۰ هزار', '+۵۰۰ هزار', '+۱ میلیون']);
      await _type(t, '15');
      expect(chips(t), ['۱۵ هزار', '۱۵۰ هزار', '۱٫۵ میلیون']);
      await _type(t, '0');
      expect(chips(t), ['۱۵ هزار', '۱۵۰ هزار', '۱٫۵ میلیون']);
      await t.tap(find.text('۱٫۵ میلیون'));
      await t.pump();
      expect(c.money, const Money(1500000, irt));
      expect(_shown(t), '۱,۵۰۰,۰۰۰');
      expect(chips(t).first, startsWith('+'));
    });

    testWidgets('go away when the user leaves', (t) async {
      await pumpField(t, showSuggestions: true);
      await _type(t, '2');
      expect(chips(t), ['۲۰ هزار', '۲۰۰ هزار', '۲ میلیون']);
      await _leave(t);
      expect(chips(t).first, startsWith('+'));
    });

    testWidgets('respect min, max and decimals', (t) async {
      await pumpField(
        t,
        currency: usd,
        language: WordsLanguage.en,
        showSuggestions: true,
        min: usd.of(20),
        max: usd.of(300),
      );
      await _type(t, '1');
      expect(chips(t), ['100']);
      await _type(t, '.');
      expect(chips(t).first, startsWith('+'));
    });

    testWidgets('follow quickAmounts', (t) async {
      await pumpField(
        t,
        showSuggestions: true,
        quickAmounts: const [1000000000, 5000000000],
      );
      await _type(t, '35');
      expect(chips(t), ['۳۵۰ میلیون', '۳٫۵ میلیارد', '۳۵ میلیارد']);
    });

    testWidgets('a mouse click does not lose them', (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await pumpField(t, showSuggestions: true);
      await _type(t, '3');
      await t.tap(find.text('۳۰۰ هزار'), kind: PointerDeviceKind.mouse);
      await t.pump();
      debugDefaultTargetPlatformOverride = null;
      expect(c.money, const Money(300000, irt));
    });

    test('AmountSuggestions.of', () {
      List<String> of(Money m, {List<int>? quick, Money? max, int count = 3}) =>
          [
            for (final s in AmountSuggestions.of(
              m,
              quickAmounts: quick,
              max: max,
              count: count,
            ))
              '$s',
          ];
      expect(of(const Money(15, irt)), [
        '15,000 IRT',
        '150,000 IRT',
        '1,500,000 IRT',
      ]);
      expect(of(usd.of(5)), ['50.00 USD', '500.00 USD']);
      expect(of(usd.of(5.5)), isEmpty);
      expect(of(usd.of(0)), isEmpty);
      expect(of(usd.of(100)), isEmpty); // already a usual amount
      expect(of(const Money(1500000, irt)), isEmpty);
      expect(of(const Money(15, irt), max: const Money(200000, irt)), [
        '15,000 IRT',
        '150,000 IRT',
      ]);
      expect(of(const Money(15, irt), count: 1), ['15,000 IRT']);
      expect(of(const Money(12345, irt), quick: const []), [
        '123,450 IRT',
        '1,234,500 IRT',
      ]);
    });
  });

  testWidgets('custom messages need not know about smart input', (t) async {
    const messages = MoneyFieldMessages(
      label: 'Betrag',
      empty: 'leer',
      min: _same,
      max: _same,
      pickCurrency: '',
      searchCurrency: '',
      changeCurrency: '',
    );
    await t.pumpWidget(
      _app(
        const MoneyWordsField(
          language: WordsLanguage.en,
          smartInput: true,
          messages: messages,
        ),
      ),
    );
    await _type(t, 'x');
    await _leave(t);
    expect(find.text("Couldn't read this amount"), findsOneWidget);
  });
}

String _same(String amount) => amount;
