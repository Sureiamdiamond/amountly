import 'package:flutter_test/flutter_test.dart';
import 'package:money_words_field/money_words_field.dart';

int? parse(String s, {int decimals = 2}) =>
    AmountFormat.parseMinor(s, decimals: decimals);

String fmt(
  int? v, {
  int decimals = 2,
  bool persian = false,
  bool trim = false,
}) =>
    AmountFormat.format(
      v,
      decimals: decimals,
      persianDigits: persian,
      trimZeros: trim,
    );

AmountEdit edit(
  String text,
  int cursor, {
  int decimals = 2,
  bool persian = false,
  int max = 12,
}) =>
    AmountFormat.edit(
      text,
      cursor,
      decimals: decimals,
      persianDigits: persian,
      maxDigits: max,
    );

void main() {
  group('parseMinor', () {
    test('decimals', () {
      expect(parse('12.5'), 1250);
      expect(parse('12.567'), 1256);
      expect(parse('۱۲٫۵'), 1250);
      expect(parse('12/5'), 1250);
      expect(parse('1,234.56'), 123456);
      expect(parse('.5'), 50);
      expect(parse('5', decimals: 3), 5000);
      expect(parse('5.25', decimals: 3), 5250);
    });

    test('no decimals ends at the point', () {
      expect(parse('12.5', decimals: 0), 12);
      expect(parse('1,500.00', decimals: 0), 1500);
      expect(parse('۱۵۰۰', decimals: 0), 1500);
    });

    test('empty', () {
      expect(parse(''), isNull);
      expect(parse('abc'), isNull);
    });
  });

  group('format', () {
    test('grouping and decimals', () {
      expect(fmt(1234567), '12,345.67');
      expect(fmt(5), '0.05');
      expect(fmt(1234, decimals: 3), '1.234');
      expect(fmt(-1250), '-12.50');
      expect(fmt(null), '');
    });

    test('trim zeros', () {
      expect(fmt(1250, trim: true), '12.5');
      expect(fmt(1200, trim: true), '12');
    });

    test('Persian digits', () {
      expect(fmt(1500000, decimals: 0, persian: true), '۱,۵۰۰,۰۰۰');
    });

    test('compact labels', () {
      expect(
        AmountFormat.compact(
          100000,
          language: WordsLanguage.fa,
          persianDigits: true,
        ),
        '۱۰۰ هزار',
      );
      expect(AmountFormat.compact(100), '100');
      expect(AmountFormat.compact(5000), '5K');
      expect(AmountFormat.compact(2000000), '2M');
    });
  });

  group('edit (typing)', () {
    test('keeps a half-typed decimal point', () {
      expect(edit('12.', -1).text, '12.');
      expect(edit('12.', -1).cursor, 3);
      expect(edit('.', -1).text, '0.');
    });

    test('groups, limits decimals', () {
      final e = edit('1234.5', -1);
      expect(e.text, '1,234.5');
      expect(e.cursor, 7);
      expect(edit('12.345', -1).text, '12.34');
      expect(edit('12.5', -1, decimals: 0).text, '12');
    });

    test('Persian digits for a whole-number currency', () {
      final e = edit('1500000', -1, decimals: 0, persian: true);
      expect(e.text, '۱,۵۰۰,۰۰۰');
      expect(e.cursor, e.text.length);
    });

    test('caret stays next to the same digit', () {
      expect(edit('19,500', 2, decimals: 0).cursor, 2);
      expect(edit('9,9999', 6, decimals: 0).text, '99,999');
      expect(edit('9,9999', 6, decimals: 0).cursor, 6);
      expect(edit('1234.56', 3).text, '1,234.56');
      expect(edit('1234.56', 3).cursor, 4);
      expect(edit('12.34', 3).cursor, 3);
      expect(edit('0.5', 1).cursor, 1);
    });

    test('leading zeros, empty input, maxDigits', () {
      expect(edit('005', -1).text, '5');
      expect(edit('000', -1).text, '0');
      expect(edit('', 0).text, '');
      final e = edit('1234567890123456789', -1);
      expect(AmountFormat.digitsOnly(e.text).length, 12);
    });
  });
}
