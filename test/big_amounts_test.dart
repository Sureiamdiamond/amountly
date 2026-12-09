import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amountly/amountly.dart';

void main() {
  final huge = BigInt.parse('1234567890123456789012'); // beyond 2^53

  group('Money beyond 2^53 (BigInt)', () {
    test('stays exact', () {
      final m = Money.fromBigInt(huge, Currency.usd);
      expect(m.fitsInt, isFalse);
      expect(m.minorBig, huge);
      expect(m.toApiString(), '12345678901234567890.12');
      expect(m.format(persianDigits: false), '12,345,678,901,234,567,890.12');
      expect(m.toJson()['minor'], '1234567890123456789012');
      expect(() => m.minor, throwsStateError);
    });

    test('small amounts normalise to the int path', () {
      final m = Money.fromBigInt(BigInt.from(1234), Currency.usd);
      expect(m, const Money(1234, Currency.usd));
      expect(m.fitsInt, isTrue);
      expect(m.minor, 1234);
      expect(m.toJson()['minor'], 1234);
    });

    test('arithmetic and comparison', () {
      final m = Money.fromBigInt(huge, Currency.usd);
      expect((m + const Money(1, Currency.usd)).minorBig, huge + BigInt.one);
      expect((m - m).isZero, isTrue);
      expect(m > const Money(5, Currency.usd), isTrue);
      expect(m.hashCode, Money.fromBigInt(huge, Currency.usd).hashCode);
    });

    test('words, parsing and conversion', () {
      final m = Money.fromBigInt(huge, Currency.usd);
      expect(
        m.toWords(language: WordsLanguage.en),
        startsWith('twelve quintillion three hundred forty-five quadrillion'),
      );
      expect(
        Money.tryParse('12,345,678,901,234,567,890.12', Currency.usd),
        m,
      );
      expect(
        Money.fromBigInt(huge, Currency.irt).convertTo(Currency.irr).minorBig,
        huge * BigInt.from(10),
      );
    });

    test('validators work on big amounts', () {
      final m = Money.fromBigInt(huge * BigInt.from(1000), Currency.irt);
      expect(MoneyValidators.multipleOf(1000, 'x')(m), isNull);
      expect(MoneyValidators.max(const Money(5, Currency.irt), 'm')(m), 'm');
    });
  });

  testWidgets('maxDigits above 15 stays exact', (tester) async {
    Money? changed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MoneyWordsField(
            language: WordsLanguage.en,
            maxDigits: 20,
            onChanged: (m) => changed = m,
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField), '12345678901234567890');
    await tester.pump();

    expect(find.text('12,345,678,901,234,567,890'), findsOneWidget);
    expect(changed?.minorBig, BigInt.parse('1234567890123456789000'));
    expect(
      find.textContaining('twelve quintillion'),
      findsOneWidget,
    );
  });

  testWidgets('default maxDigits is 12', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MoneyWordsField(language: WordsLanguage.en),
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField), '1234567890123456');
    await tester.pump();
    expect(find.text('123,456,789,012'), findsOneWidget);
  });
}
