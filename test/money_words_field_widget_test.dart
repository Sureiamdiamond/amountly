import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_words_field/money_words_field.dart';

Widget _app(Widget child) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  testWidgets('English: typing formats and spells the amount', (tester) async {
    Money? changed;
    await tester.pumpWidget(
      _app(
        MoneyWordsField(
          language: WordsLanguage.en,
          onChanged: (m) => changed = m,
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '1234.5');
    await tester.pump();

    expect(find.text('1,234.5'), findsOneWidget);
    expect(
      find.text('one thousand two hundred thirty-four dollars and fifty cents'),
      findsOneWidget,
    );
    expect(changed, const Money(123450, Currency.usd));
  });

  testWidgets('Persian: Toman with Persian digits and words', (tester) async {
    await tester.pumpWidget(
      _app(
        const MoneyWordsField(
          language: WordsLanguage.fa,
          initialCurrency: Currency.irt,
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '1500000');
    await tester.pump();

    expect(find.text('۱,۵۰۰,۰۰۰'), findsOneWidget);
    expect(find.text('یک میلیون و پانصد هزار تومان'), findsOneWidget);
  });

  testWidgets('accepts Persian digits from the keyboard', (tester) async {
    await tester.pumpWidget(
      _app(
        const MoneyWordsField(
          language: WordsLanguage.fa,
          initialCurrency: Currency.irt,
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField), '۲۵۰۰۰');
    await tester.pump();
    expect(find.text('۲۵,۰۰۰'), findsOneWidget);
  });

  testWidgets('no decimals for yen', (tester) async {
    final controller = MoneyFieldController(currency: Currency.jpy);
    await tester.pumpWidget(
      _app(MoneyWordsField(language: WordsLanguage.en, controller: controller)),
    );
    await tester.enterText(find.byType(TextFormField), '12.5');
    await tester.pump();
    expect(controller.minor, 12);
  });

  testWidgets('quick chip adds major units', (tester) async {
    final controller = MoneyFieldController(value: Currency.usd.of(5));
    await tester.pumpWidget(
      _app(MoneyWordsField(language: WordsLanguage.en, controller: controller)),
    );

    await tester.tap(find.text('+10'));
    await tester.pump();

    expect(controller.money, Currency.usd.of(15));
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('chip never exceeds max', (tester) async {
    final controller = MoneyFieldController(value: Currency.usd.of(95));
    await tester.pumpWidget(
      _app(
        MoneyWordsField(
          language: WordsLanguage.en,
          controller: controller,
          max: Currency.usd.of(100),
        ),
      ),
    );
    await tester.tap(find.text('+10'));
    await tester.pump();
    expect(controller.money, Currency.usd.of(100));
  });

  testWidgets('currency picker switches the currency', (tester) async {
    final controller = MoneyFieldController(value: Currency.usd.of(10));
    Currency? picked;
    await tester.pumpWidget(
      _app(
        MoneyWordsField(
          language: WordsLanguage.en,
          controller: controller,
          onCurrencyChanged: (c) => picked = c,
        ),
      ),
    );

    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Euro'));
    await tester.pumpAndSettle();

    expect(picked, Currency.eur);
    expect(controller.currency, Currency.eur);
    expect(find.text('ten euros'), findsOneWidget);
  });

  testWidgets('Toman → Rial via controller converts the amount', (
    tester,
  ) async {
    final controller = MoneyFieldController(
      value: const Money(150000, Currency.irt),
    );
    await tester.pumpWidget(
      _app(MoneyWordsField(language: WordsLanguage.fa, controller: controller)),
    );

    controller.currency = Currency.irr;
    await tester.pump();

    expect(find.text('۱,۵۰۰,۰۰۰'), findsOneWidget);
    expect(find.text('یک میلیون و پانصد هزار ریال'), findsOneWidget);
  });

  testWidgets('validates required, min and max', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      _app(
        Form(
          key: formKey,
          child: MoneyWordsField(
            language: WordsLanguage.en,
            isRequired: true,
            min: Currency.usd.of(10),
            max: Currency.usd.of(100),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Please enter an amount'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '5');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('The minimum amount is 10.00 USD'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '500');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('The maximum amount is 100.00 USD'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '50');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('a limit in Toman is converted when the field uses Rial', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    final controller = MoneyFieldController(currency: Currency.irr);
    await tester.pumpWidget(
      _app(
        Form(
          key: formKey,
          child: MoneyWordsField(
            language: WordsLanguage.fa,
            controller: controller,
            min: const Money(10000, Currency.irt), // = 100,000 Rial
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '50000');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.enterText(find.byType(TextFormField), '150000');
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('can hide words and chips', (tester) async {
    await tester.pumpWidget(
      _app(
        MoneyWordsField(
          language: WordsLanguage.en,
          initialValue: Currency.usd.of(10),
          showWords: false,
          quickAmounts: const [],
        ),
      ),
    );
    expect(find.text('ten dollars'), findsNothing);
    expect(find.byType(ActionChip), findsNothing);
  });
}
