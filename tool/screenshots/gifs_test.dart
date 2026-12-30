// Films every feature for the README, in English and in Persian:
//   flutter test --update-goldens tool/screenshots/gifs_test.dart
//   bash tool/screenshots/make_gifs.sh
// (the "Screenshots" GitHub workflow does both).
import 'dart:convert';

import 'package:amountly/amountly.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'film.dart';

void main() {
  setUpAll(loadFonts);

  film('typing', 'Spelled out as you type', 'مبلغ به حروف هنگام تایپ',
      (f) async {
    await f.open(
      MoneyWordsField(language: f.language, initialCurrency: f.currency),
    );
    await f.hold(600);
    await f.type(f.say('1250000.75', '14500000'), pace: 260, then: 2200);
  });

  film('smart', 'Write it your way', 'هر جور بنویسی می‌خواند', (f) async {
    final c = MoneyFieldController(currency: f.currency);
    void start(IconData icon, String en, String persian) {
      c
        ..clear()
        ..currency = f.currency;
      f.note(icon, f.say(en, persian));
    }

    start(Icons.keyboard_outlined, 'Type words', 'با حروف بنویس');
    await f.open(
      MoneyWordsField(
        language: f.language,
        controller: c,
        smartInput: true,
        quickAmounts: const [],
      ),
    );
    await f.type(f.say('two and a half million', 'دو میلیون و نیم'), then: 900);
    await f.leave();

    start(Icons.bolt_outlined, 'Keep it short', 'کوتاه بنویس');
    await f.type(f.say('1.5m', '۱٫۵ میلیون'), pace: f.say(220, 110), then: 800);
    await f.leave(then: 1300);

    final pasted = f.say('€1.234,56', '25,000,000 ریال');
    start(Icons.content_paste, 'Paste $pasted', 'پیست کن: $pasted');
    await f.hold(700);
    await f.paste(pasted);

    start(Icons.help_outline, 'Two meanings? It asks', 'دو معنی دارد؟ می‌پرسد');
    await f.type(f.say('12.500', 'دو میلیون و پانصد'), pace: f.say(200, 90));
    await f.tap(find.text(f.say('12,500 USD', '۲,۵۰۰,۰۰۰ تومان')), then: 2000);
  });

  film('suggest', 'Suggestions while typing', 'پیشنهاد هنگام تایپ', (f) async {
    final c = MoneyFieldController(currency: f.currency);
    await f.open(
      MoneyWordsField(
        language: f.language,
        controller: c,
        currencies: [f.currency],
        showSuggestions: true,
        quickAmounts: const [100000, 500000, 1000000],
      ),
    );
    await f.type(f.say('25', '15'), pace: 500, then: 1300);
    await f.tap(find.text(f.say('250K', '۱٫۵ میلیون')), then: 1700);
    c.clear();
    await f.type(f.say('1', '3'), then: 1100);
    await f.tap(find.text(f.say('1M', '۳۰۰ هزار')), then: 1900);
  });

  film('message', 'From speech or a message', 'از گفتار یا پیامک', (f) async {
    final c = MoneyFieldController(currency: f.currency);
    String quote(String text) => f.say('“$text”', '«$text»');
    await f.open(
      MoneyWordsField(
        language: f.language,
        controller: c,
        quickAmounts: const [],
      ),
    );
    final said = f.say('twelve dollars and five cents', 'دو میلیون و نیم');
    final words = said.split(' ');
    for (var i = 1; i <= words.length; i++) {
      f.note(Icons.mic_none, quote(words.take(i).join(' ')));
      await f.hold(i < words.length ? 300 : 800);
    }
    c.readText(said);
    await f.hold(1900);

    c.clear();
    final sms = f.say(r'Total: $1,249.99', 'مبلغ: 45,000,000 ریال');
    f.note(Icons.sms_outlined, quote(sms));
    await f.hold(1100);
    c.readText(sms);
    await f.hold(2200);
  });

  film('picker', '23 currencies', '۲۳ ارز', (f) async {
    await f.open(
      MoneyWordsField(
        language: f.language,
        initialValue: f.currency.of(1250),
      ),
    );
    await f.hold(900);
    await f.tap(find.byIcon(Icons.arrow_drop_down));
    await f.type(f.say('yen', 'یورو'), pace: 220, then: 700);
    await f.tap(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text(f.say('Japanese yen', 'یورو')),
      ),
      then: 2000,
    );
  });

  film('currency', 'Switch and convert', 'تغییر و تبدیل ارز', (f) async {
    const inDollars = {'USD': 1.0, 'EUR': 1.09, 'GBP': 1.27};
    final c = MoneyFieldController(
      value: f.say(Currency.usd.of(1000), Currency.irt.of(1500000)),
      exchangeRate: (from, to) => inDollars[from.code]! / inDollars[to.code]!,
    );
    final currencies = f.say(
      const [Currency.usd, Currency.eur, Currency.gbp],
      const [Currency.irt, Currency.irr],
    );
    await f.open(
      Column(
        children: [
          ListenableBuilder(
            listenable: c,
            builder: (context, _) => SegmentedButton<Currency>(
              showSelectedIcon: false,
              segments: [
                for (final currency in currencies)
                  ButtonSegment(
                    value: currency,
                    label: Text(currency.label(persian: f.fa)),
                  ),
              ],
              selected: {c.currency},
              onSelectionChanged: (picked) => c.currency = picked.single,
            ),
          ),
          const SizedBox(height: 18),
          MoneyWordsField(
            language: f.language,
            controller: c,
            showCurrencyPicker: false,
            quickAmounts: const [],
          ),
        ],
      ),
    );
    await f.hold(1300);
    for (final currency in [...currencies.skip(1), currencies.first]) {
      await f.tap(find.text(currency.label(persian: f.fa)), then: 1600);
    }
  });

  film('chips', 'Quick amounts', 'مبلغ‌های سریع', (f) async {
    await f.open(
      MoneyWordsField(
        language: f.language,
        initialCurrency: f.currency,
        currencies: [f.currency],
      ),
    );
    await f.hold(700);
    await f.tap(find.text(f.say('+100', '+۱ میلیون')));
    await f.tap(find.text(f.say('+100', '+۵۰۰ هزار')));
    await f.tap(find.text(f.say('+50', '+۱۰۰ هزار')), then: 1900);
  });

  film('validation', 'Validation', 'اعتبارسنجی', (f) async {
    await f.open(
      MoneyWordsField(
        language: f.language,
        initialCurrency: f.currency,
        currencies: [f.currency],
        min: f.currency.of(f.say(10, 10000)),
        max: f.currency.of(f.say(5000, 5000000)),
        autovalidateMode: AutovalidateMode.always,
        quickAmounts: const [],
      ),
    );
    final start = f.say('2', '5000');
    await f.paste(start, then: 1300);
    await f.type(f.say('5000', '0000'), after: start, pace: 420, then: 1500);
    await f.paste(f.say('2500', '5000000'), then: 1900);
  });

  film('api', 'Persian on screen, Latin to the API',
      'فارسی روی صفحه، لاتین برای API', (f) async {
    final c = MoneyFieldController(currency: Currency.irt);
    await f.open(
      Column(
        children: [
          MoneyWordsField(
            language: WordsLanguage.fa,
            controller: c,
            currencies: const [Currency.irt],
            quickAmounts: const [],
          ),
          const SizedBox(height: 16),
          _Json(c),
        ],
      ),
    );
    await f.type('1250000', pace: 330, then: 2200);
  });

  film('large', 'Huge amounts stay exact', 'مبلغ‌های خیلی بزرگ', (f) async {
    await f.open(
      MoneyWordsField(
        language: f.language,
        initialCurrency: f.currency,
        currencies: [f.currency],
        maxDigits: 20,
        quickAmounts: const [],
      ),
    );
    await f.type('12345678901234567890', pace: 170, then: 2600);
  });

  film('digits', 'Persian digits as you type', 'ارقام فارسی هنگام تایپ',
      (f) async {
    await f.open(
      const MoneyWordsField(
        language: WordsLanguage.fa,
        initialCurrency: Currency.irt,
        currencies: [Currency.irt],
        quickAmounts: [],
      ),
    );
    const keys = '9876543';
    for (var i = 1; i <= keys.length; i++) {
      f.note(Icons.keyboard_outlined, keys.substring(0, i));
      await f.paste(keys.substring(0, i), then: i < keys.length ? 380 : 2000);
    }
  });

  film('edit', 'Edit anywhere', 'ویرایش وسط عدد', (f) async {
    f.note(
      Icons.edit_outlined,
      f.say('The caret stays where you type', 'مکان‌نما سر جایش می‌ماند'),
    );
    await f.open(
      MoneyWordsField(
        language: f.language,
        initialValue: f.currency.of(1250000),
        currencies: [f.currency],
        quickAmounts: const [],
      ),
    );
    await f.hold(700);
    await f.putCaret(3);
    for (final digit in ['9', '9', '9']) {
      await f.insert(digit);
    }
    for (var i = 0; i < 3; i++) {
      await f.backspace(then: i < 2 ? 550 : 1500);
    }
  });

  film('pence', 'Pounds and pence', 'پوند و پنس', (f) async {
    await f.open(
      MoneyWordsField(
        language: f.language,
        initialCurrency: Currency.gbp,
        currencies: const [Currency.gbp],
        britishAnd: true,
        quickAmounts: const [],
      ),
    );
    await f.type('1', then: 900);
    await f.type('.01', after: '1', pace: 350, then: 1300);
    await f.paste('', then: 300);
    await f.type('102.02', pace: 350, then: 2000);
  });

  film('unit', 'Your own unit', 'واحد خودت', (f) async {
    const gold = Currency(
      code: 'GOLD',
      symbol: 'g',
      nameEn: 'Gold',
      nameFa: 'طلا',
      unitEn: 'gram of gold',
      unitPluralEn: 'grams of gold',
      unitFa: 'گرم طلا',
      decimals: 3,
      minorEn: 'milligram',
      minorPluralEn: 'milligrams',
      minorFa: 'میلی‌گرم',
      quickAmounts: [1, 5, 10],
    );
    await f.open(
      MoneyWordsField(
        language: f.language,
        initialCurrency: gold,
        currencies: const [gold],
      ),
    );
    await f.hold(500);
    await f.type('2.5', pace: 500, then: 1700);
    await f.tap(find.text(f.say('+10', '+۱۰')), then: 2000);
  });

  film('own_field', 'Words under your own field', 'حروف زیر فیلد خودت',
      (f) async {
    final c = TextEditingController();
    await f.open(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OwnField(c, fa: f.fa),
          AmountWordsText(
            controller: c,
            currency: f.currency,
            language: f.language,
            padding: const EdgeInsets.only(top: 10, left: 6, right: 6),
          ),
        ],
      ),
    );
    await f.hold(500);
    await f.type(f.say('12500', '3750000'), pace: 330, then: 2100);
  });

  film('rial', 'Field in Rial, words in Toman', 'فیلد ریال، حروف تومان',
      (f) async {
    final c = TextEditingController();
    await f.open(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _OwnField(c, fa: true, unit: 'ریال'),
            AmountWordsText(
              controller: c,
              currency: Currency.irr,
              wordsCurrency: Currency.irt,
              language: WordsLanguage.fa,
              padding: const EdgeInsets.only(top: 10, left: 6, right: 6),
            ),
          ],
        ),
      ),
    );
    await f.hold(500);
    await f.type('25000000', pace: 330, then: 2200);
  });

  film('short', 'Prefix and short numbers', 'پیشوند و عدد فشرده', (f) async {
    final c = TextEditingController();
    await f.open(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OwnField(c, fa: f.fa),
          const SizedBox(height: 14),
          ListenableBuilder(
            listenable: c,
            builder: (context, _) {
              final typed = int.tryParse(c.latinText.replaceAll(',', ''));
              return Text(
                typed == null
                    ? ''
                    : AmountFormat.abbreviate(typed, persian: f.fa),
                style: const TextStyle(
                  color: green,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          AmountWordsText(
            controller: c,
            currency: f.currency,
            language: f.language,
            prefix: f.say('You pay ', 'معادل: '),
          ),
        ],
      ),
    );
    await f.hold(400);
    await f.type('1500000', pace: 360, then: 2200);
  });

  film('negative', 'Negative amounts', 'مبلغ منفی', (f) async {
    final c = MoneyFieldController(
      currency: f.currency,
      allowNegative: true,
    );
    f.note(Icons.remove_circle_outline, f.say('Type a minus', 'منفی تایپ کن'));
    await f.open(
      MoneyWordsField(
        language: f.language,
        controller: c,
        smartInput: true,
        quickAmounts: const [],
      ),
    );
    await f.hold(500);
    await f.type(f.say('-1250', '-2500000'), pace: 260, then: 1800);
    await f.leave();
    c.clear();
    f.note(Icons.keyboard_outlined, f.say('Or say it', 'یا با حروف'));
    await f.type(
      f.say('minus five thousand', 'منفی پنج هزار'),
      pace: f.say(120, 110),
      then: 2200,
    );
  });

  film('total', 'Add up amounts', 'جمع مبالغ', (f) async {
    final amounts = f.fa
        ? const [
            Money(1250000, Currency.irt),
            Money(480000, Currency.irt),
            Money(2000000, Currency.irt),
          ]
        : const [
            Money(120000, Currency.usd),
            Money(48000, Currency.usd),
            Money(200000, Currency.usd),
          ];
    final count = ValueNotifier(1);
    final add = f.say('Add item', 'قلم جدید');
    await f.open(
      ValueListenableBuilder(
        valueListenable: count,
        builder: (context, shown, _) {
          final items = amounts.take(shown).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final money in items)
                MoneyText(
                  money,
                  language: f.language,
                  showWords: false,
                ),
              const Divider(height: 14),
              MoneyText(
                items.total(f.currency),
                language: f.language,
                showWords: true,
                style: const TextStyle(
                  color: green,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () => count.value = shown % amounts.length + 1,
                child: Text(add),
              ),
            ],
          );
        },
      ),
    );
    await f.hold(1200);
    await f.tap(find.text(add), then: 1600);
    await f.tap(find.text(add), then: 2600);
  });

  film('cheque', 'Cheque style', 'سبک چک', (f) async {
    final c = MoneyFieldController(currency: f.currency);
    await f.open(
      Column(
        children: [
          MoneyWordsField(
            language: f.language,
            controller: c,
            currencies: [f.currency],
            chequeStyle: true,
            showScale: true,
            quickAmounts: const [],
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: c,
            builder: (context, _) => c.money == null
                ? const SizedBox()
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: mint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: MoneyText(
                      c.money!,
                      language: f.language,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
    await f.hold(400);
    await f.type(f.say('1500000', '15000000'), pace: 330, then: 2200);
  });
}

/// The field an app already has, in a style of its own.
class _OwnField extends StatelessWidget {
  const _OwnField(this.controller, {required this.fa, this.unit});

  final TextEditingController controller;
  final bool fa;
  final String? unit;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        inputFormatters: [AmountInputFormatter(persianDigits: fa)],
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFFFF3CC),
          prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
          suffixText: unit,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      );
}

/// What the app sends to its server.
class _Json extends StatelessWidget {
  const _Json(this.controller);

  final MoneyFieldController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final body = jsonEncode({
            'amount': controller.apiValue,
            'currency': controller.currency.code,
          });
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF10241A),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'POST /transfer\n$body',
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                color: Color(0xFF9BE3B8),
                fontSize: 13,
                height: 1.6,
              ),
            ),
          );
        },
      );
}
