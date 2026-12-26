import 'currency.dart';
import 'money.dart';
import 'number_names.dart';

/// Reads an amount the way people write it: the reverse of `NumberToWords`.
///
/// ```dart
/// AmountReader.read('دو میلیون و نیم', currency: Currency.irt);
/// // 2,500,000 IRT
/// AmountReader.read('25,000,000 ریال', currency: Currency.irt);
/// // 2,500,000 IRT, converted from Rial
/// AmountReader.read(r'$1.5m', currency: Currency.usd);
/// // 1,500,000.00 USD
/// ```
///
/// It understands
///
/// * words in Persian and English, alone or mixed with digits
///   («۲ میلیون و پانصد هزار», `two and a half million`)
/// * short forms: `500k`, `1.5m`, `2bn`, `3 lakh`
/// * Latin, Persian and Arabic-Indic digits, grouped with `,` `.` `/` `'` or
///   spaces (`1.234,56 €`, `۲/۵۰۰/۰۰۰`)
/// * the currency by name, code or symbol, before or after the number
/// * an amount written twice, in digits and in words or in Rial and in Toman,
///   as on cheques and invoices. Both must agree.
///
/// **When in doubt, it says so.** Text it does not understand from start to end
/// gives nothing. Text that can mean two amounts gives both, see [readings].
///
/// Pure Dart, no Flutter needed.
abstract final class AmountReader {
  /// Reads [text] and returns the amount in [currency], or `null` when it is
  /// not an amount or could mean more than one.
  ///
  /// When the text names another currency the amount is converted: Toman and
  /// Rial always (Rial to Toman rounds down), any other pair only if [rate]
  /// knows it. Without a rate the result is `null`, never the bare number.
  ///
  /// See [readings] for [currencies] and the separators.
  static Money? read(
    String text, {
    required Currency currency,
    ExchangeRate? rate,
    Iterable<Currency> currencies = Currency.common,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    final all = readings(
      text,
      fallback: currency,
      currencies: currencies,
      thousandsSeparator: thousandsSeparator,
      decimalSeparator: decimalSeparator,
    );
    if (all.length != 1) return null;
    final found = all.single;
    if (found.currency == currency) return found;
    if (!canConvert(found.currency, currency, rate: rate)) return null;
    return found.convertTo(currency, rate: rate);
  }

  /// Every amount [text] can mean, in the currency **it names**, the likeliest
  /// first. Empty when it is not an amount; more than one when you should ask:
  ///
  /// ```dart
  /// AmountReader.readings('دو میلیون و پانصد', fallback: Currency.irt);
  /// // [2,500,000 IRT, 2,000,500 IRT]   as people say it, as banks write it
  /// AmountReader.readings('12.500', fallback: Currency.usd);
  /// // [12.50 USD, 12,500.00 USD]
  /// ```
  ///
  /// [fallback] is used when the text names no currency (without it such a
  /// text gives nothing), and wins when the name fits several currencies
  /// (`dollar`, «ریال»). [currencies] settles the rest (`dinar` is Kuwaiti if
  /// that is the only dinar in the list) and teaches the reader your own
  /// currencies; the built-in ones are always understood.
  ///
  /// [thousandsSeparator] and [decimalSeparator] only matter for numbers that
  /// could be read both ways, such as `1.250`.
  static List<Money> readings(
    String text, {
    Currency? fallback,
    Iterable<Currency> currencies = Currency.common,
    String thousandsSeparator = ',',
    String decimalSeparator = '.',
  }) {
    if (text.length > _maxLength) return const [];
    final names = _Names.of(currencies, fallback);
    final found = <Money>[];
    for (final variant in _colloquial(_fold(text))) {
      for (final money in _readOne(
        variant,
        names,
        fallback: fallback,
        currencies: currencies,
        thousandsSeparator: thousandsSeparator,
        decimalSeparator: decimalSeparator,
      )) {
        if (!found.contains(money)) found.add(money);
      }
    }
    if (found.isEmpty || found.length > _maxReadings) return const [];
    return List.unmodifiable(found);
  }

  /// One reading of [folded] text, see [readings].
  static List<Money> _readOne(
    String folded,
    _Names names, {
    Currency? fallback,
    required Iterable<Currency> currencies,
    required String thousandsSeparator,
    required String decimalSeparator,
  }) {
    final parts = _tokenize(folded, names);
    if (parts == null) return const [];

    final segments = <_Segment>[];
    for (final tokens in parts) {
      final s = _Segment.scan(tokens, names);
      if (s == null) return const [];
      if (s.tokens.isNotEmpty) segments.add(s);
    }

    // "2,500,000 (two million five hundred thousand) toman": the currency may
    // stand in one part only.
    Set<Currency>? shared;
    for (final s in segments) {
      final named = s.named;
      if (named == null) continue;
      shared = shared == null ? named : shared.intersection(named);
    }

    List<Money>? result;
    for (final s in segments.where((s) => s.hasNumber)) {
      final named = s.named ?? shared;
      final possible = named == null
          ? [if (fallback != null) fallback]
          : _settle(named, fallback, currencies, onlyMinor: s.namedByMinor);
      final found = [
        for (final currency in possible)
          ..._Evaluator(
            s.tokens,
            names,
            currency,
            thousandsSeparator,
            decimalSeparator,
          ).readings(),
      ];
      result = result == null
          ? found
          : [
              // Written twice: keep what both parts say.
              for (final a in result)
                for (final b in found)
                  if (_agree(a, b)) b.currency == fallback ? b : a,
            ];
    }
    return result ?? const [];
  }

  /// Longer texts are not amounts. (36 digits in words take some 600 letters.)
  static const int _maxLength = 1000;

  /// More than this is not a question anyone can answer.
  static const int _maxReadings = 4;

  /// Which currencies a name can stand for here.
  static List<Currency> _settle(
    Set<Currency> named,
    Currency? fallback,
    Iterable<Currency> currencies, {
    required bool onlyMinor,
  }) {
    if (fallback != null && named.contains(fallback)) return [fallback];
    final offered = currencies.where(named.contains).toSet().toList();
    if (offered.length == 1) return offered;
    if (!onlyMinor) {
      // A bare "$" or "dollar" is US, a bare «ریال» is Iranian, unless only
      // others are offered.
      final likely = offered.isEmpty ? named : offered;
      for (final c in const [Currency.usd, Currency.irr]) {
        if (likely.contains(c)) return [c];
      }
    }
    return offered.isEmpty ? named.toList() : offered;
  }

  /// Whether an amount that was written twice says the same thing twice.
  static bool _agree(Money a, Money b) {
    if (a.currency == b.currency) return a == b;
    if (!canConvert(a.currency, b.currency)) return false;
    return a.convertTo(Currency.irr) == b.convertTo(Currency.irr);
  }
}

// --------------------------------------------------------- everyday phrases

/// Words people write that are not in the number tables: «ربع میلیون» is a
/// quarter of a million. Applied to folded text, before anything else.
const _plainRewrites = <(String, String)>[
  ('سی صد', 'سیصد'),
  ('هشصد', 'هشتصد'),
  ('دیویست', 'دویست'),
  ('هیژده', 'هجده'),
  ('ربع میلیون', 'دویست و پنجاه هزار'),
  ('سه چهارم میلیون', 'هفتصد و پنجاه هزار'),
  ('می باشد', ' '),
  ('میباشد', ' '),
  ('a quarter of a million', '250 thousand'),
  ('a quarter million', '250 thousand'),
  ('quarter million', '250 thousand'),
  ('three quarters of a million', '750 thousand'),
  ('three quarters million', '750 thousand'),
];

final _patternRewrites = <(RegExp, String Function(Match))>[
  // «۲۵۰ ت» and «۲۵۰ هزار ت»: short for تومن.
  (
    RegExp(r'(\d|هزار|میلیون|میلیارد)\s*ت(?!\p{L})', unicode: true),
    (m) => '${m[1]} تومن',
  ),
  // «۵ میل»: short for میلیون.
  (RegExp(r'(\d)\s*میل(?!\p{L})', unicode: true), (m) => '${m[1]} میلیون'),
  // «۱۰ همت»: a trillion.
  (
    RegExp(r'(\d+|ده)\s*همت(?!\p{L})', unicode: true),
    (m) => '${m[1]} تریلیون',
  ),
  (RegExp(r'(\d)\s*grand(?!\p{L})', unicode: true), (m) => '${m[1]} thousand'),
  (RegExp(r'(\d)\s*bucks?(?!\p{L})', unicode: true), (m) => '${m[1]} dollars'),
  (RegExp(r'(\d)\s*mill?(?!\p{L})', unicode: true), (m) => '${m[1]} million'),
  (
    RegExp(r'(\d)\s*(?:cents?|c|¢)(?!\p{L})', unicode: true),
    (m) => '${m[1]} cents',
  ),
  (RegExp(r'(\d)\s*½'), (m) => '${m[1]}.5'),
  (RegExp('½'), (m) => '0.5'),
];

/// «one point five million».
final _pointWords = RegExp(r'\b([a-z]+) point ([a-z]+)\b');

/// A number and the short تومن and nothing else. The written تومان is taken
/// as written: the reader must read back what the package writes.
final _tomanAlone = RegExp(r'^(\d+|\p{L}+) تومن$', unicode: true);

/// Everyday phrasing rewritten for the reader, on folded text. Returns more
/// than one text when the words may mean two amounts: «دو تومن» is 2 toman as
/// written, or 2,000 toman as people say it. The caller then asks.
List<String> _colloquial(String folded) {
  var t = folded.trim();
  for (final (from, to) in _plainRewrites) {
    t = t.replaceAll(from, to);
  }
  for (final (pattern, to) in _patternRewrites) {
    t = t.replaceAllMapped(pattern, to);
  }
  t = t.replaceAllMapped(_pointWords, (m) {
    final whole = _ones[m[1]!];
    final part = _ones[m[2]!];
    if (whole == null || part == null || part > 9) return m[0]!;
    return '$whole.$part';
  });
  t = t.replaceAll(RegExp(' +'), ' ').trim();

  final alone = _tomanAlone.firstMatch(t);
  if (alone == null) return [t];
  final word = alone[1]!;
  final digits = int.tryParse(word);
  if (digits != null) {
    if (digits >= 1000) return [t];
    return [t, '$word هزار تومن'];
  }
  final isSmallWord = _ones.containsKey(word) ||
      _tens.containsKey(word) ||
      _hundreds.containsKey(word) ||
      word == _faHundred;
  return isSmallWord ? [t, '$word هزار تومن'] : [t];
}

// ------------------------------------------------------------------ folding

/// Brings the many ways to type the same text to one form: Latin digits, lower
/// case, one shape for ی and ک, plain spaces, no half-spaces, vowel marks or
/// direction marks.
String _fold(String input) {
  final b = StringBuffer();
  for (final r in input.toLowerCase().runes) {
    if (r >= 0x06F0 && r <= 0x06F9) {
      b.writeCharCode(0x30 + r - 0x06F0);
    } else if (r >= 0x0660 && r <= 0x0669) {
      b.writeCharCode(0x30 + r - 0x0660);
    } else if (_isInvisible(r)) {
      continue;
    } else if (r <= 0x20 ||
        r == 0xA0 ||
        r == 0x202F ||
        r == 0x3000 ||
        (r >= 0x2000 && r <= 0x200A)) {
      b.write(' ');
    } else {
      b.write(_sameAs[r] ?? String.fromCharCode(r));
    }
  }
  return b.toString();
}

bool _isInvisible(int r) =>
    r == 0x0640 || // kashida
    r == 0x0670 ||
    (r >= 0x064B && r <= 0x0655) || // vowel marks
    r == 0x00AD ||
    r == 0x061C ||
    r == 0xFEFF ||
    (r >= 0x200B && r <= 0x200F) || // half-space and direction marks
    (r >= 0x202A && r <= 0x202E) ||
    (r >= 0x2060 && r <= 0x2069);

const _sameAs = <int, String>{
  0x064A: 'ی', // ي
  0x0649: 'ی', // ى
  0x0643: 'ک', // ك
  0x0629: 'ه', // ة
  0x06C0: 'ه', // ۀ
  0x06C1: 'ه', // ہ
  0x06BE: 'ه', // ھ
  0x0622: 'ا', // آ
  0x0623: 'ا', // أ
  0x0625: 'ا', // إ
  0x0624: 'و', // ؤ
  0x060C: ',', // ،
  0x2019: "'",
  0x2018: "'",
  0x02BC: "'",
  0x2010: '-',
  0x2011: '-',
  0x2012: '-',
  0x2013: '-',
  0x2014: '-',
  0x2212: '-',
};

// ------------------------------------------------------------------- tokens

enum _Kind { number, word, currency, minus }

class _Token {
  const _Token(this.kind, this.text, [this.currencies = const {}]);

  final _Kind kind;

  /// The digits with their separators, or the word.
  final String text;

  /// For a symbol such as `$`: the currencies it stands for.
  final Set<Currency> currencies;
}

final _letters = RegExp(r'\p{L}+', unicode: true);
final _sign = RegExp('^ *[-+]');

/// "1500/-" and "15.-" are ways to say "and no cents".
final _noCents = RegExp(r'[./,][-=]{1,2}(?![0-9])');

const _separators = <String>{',', '.', '/', "'", '_', '٬', '٫'};
const _ignored = <String>{
  ' ', '.', ',', ':', ';', '؛', '!', '"', "'", '«', '»', '“', '”', '„', //
  '#', '*', '~', '≈',
};
const _breaks = <String>{'(', ')', '[', ']', '='};

bool _isDigit(String s, int i) {
  if (i >= s.length) return false;
  final c = s.codeUnitAt(i);
  return c >= 0x30 && c <= 0x39;
}

/// Splits folded text into parts (at brackets, `=` and «معادل») of tokens, or
/// returns `null` when it holds something that is not part of an amount.
List<List<_Token>>? _tokenize(String s, _Names names) {
  final parts = <List<_Token>>[[]];
  var i = 0;
  while (i < s.length) {
    final ch = s[i];

    if (_isDigit(s, i)) {
      final end = _numberEnd(s, i);
      parts.last.add(_Token(_Kind.number, s.substring(i, end)));
      i = end;
      final tail = _noCents.matchAsPrefix(s, i);
      if (tail != null) i = tail.end;
      continue;
    }

    final symbol = names.symbolAt(s, i);
    if (symbol != null) {
      parts.last.add(_Token(_Kind.currency, symbol, names.symbols[symbol]!));
      i += symbol.length;
      continue;
    }

    final letters = _letters.matchAsPrefix(s, i);
    if (letters != null) {
      final word = letters[0]!;
      for (final w in names.knows(word) ? [word] : names.split(word)) {
        if (_restatements.contains(w)) {
          parts.add([]);
        } else {
          parts.last.add(_Token(_Kind.word, w));
        }
      }
      i = letters.end;
      // twenty-five
      if (i + 1 < s.length &&
          s[i] == '-' &&
          _letters.matchAsPrefix(s, i + 1) != null) {
        i++;
      }
      continue;
    }

    i++;
    if (_ignored.contains(ch)) continue;
    if (_breaks.contains(ch)) {
      parts.add([]);
    } else if (ch == '-') {
      parts.last.add(const _Token(_Kind.minus, '-'));
    } else if (ch == '&') {
      parts.last.add(const _Token(_Kind.word, 'and'));
    } else if (ch == '+' &&
        parts.every((p) => p.isEmpty) &&
        !_sign.hasMatch(s.substring(i))) {
      continue; // +500
    } else {
      return null;
    }
  }
  return parts;
}

/// Where the number that starts at [start] ends, including separators inside
/// it. Spaces count when they group by three: `1 250 000`.
int _numberEnd(String s, int start) {
  var i = start;
  while (_isDigit(s, i)) {
    i++;
  }
  var spaced = i - start <= 3;
  while (i < s.length) {
    if (_separators.contains(s[i]) && _isDigit(s, i + 1)) {
      spaced = false;
    } else if (!(spaced &&
        s[i] == ' ' &&
        _isDigit(s, i + 1) &&
        _isDigit(s, i + 2) &&
        _isDigit(s, i + 3) &&
        !_isDigit(s, i + 4))) {
      break;
    }
    i++;
    while (_isDigit(s, i)) {
      i++;
    }
  }
  return i;
}

// -------------------------------------------------------------------- words

Map<String, int> _indexed(List<String> fa, List<String> en, int times) => {
      for (final list in [fa, en])
        for (var i = 0; i < list.length; i++)
          if (list[i].isNotEmpty) _fold(list[i]): i * times,
    };

/// 0 to 19, with common spellings and spoken forms.
final Map<String, int> _ones = {
  ..._indexed(faOnes, enOnes, 1),
  'یه': 1,
  'چار': 4,
  'شیش': 6,
  'پونزده': 15,
  'شونزده': 16,
  'هیفده': 17,
  'هیجده': 18,
  'هژده': 18,
};

final Map<String, int> _tens = {
  ..._indexed(faTens, enTens, 10),
  'fourty': 40,
};

/// Persian only: 200 to 900 are single words. «صد» works like `hundred`.
final Map<String, int> _hundreds = {
  for (var i = 2; i < faHundreds.length; i++) faHundreds[i]: i * 100,
  'چارصد': 400,
  'پونصد': 500,
  'شیشصد': 600,
};

const _faHundred = 'صد';
const _enHundred = 'hundred';

/// Powers of ten.
final Map<String, int> _scales = {
  ..._indexed(faScales, enScales, 3),
  for (var i = 1; i < enScales.length; i++) '${enScales[i]}s': i * 3,
  'ملیون': 6,
  'ملیارد': 9,
  'lakh': 5,
  'lakhs': 5,
  'lac': 5,
  'lacs': 5,
  'crore': 7,
  'crores': 7,
};

/// Scales nobody leaves the next one out after: "two million five hundred" is
/// 2,000,500 in English.
final Set<String> _strictScales = {
  for (final w in enScales) ...[w, '${w}s'],
};

/// Only right after digits: `1.5m`.
const _shortScales = <String, int>{
  'k': 3,
  'm': 6,
  'mm': 6,
  'mn': 6,
  'b': 9,
  'bn': 9,
  't': 12,
  'tn': 12,
  'trn': 12,
  'cr': 7,
};

const _and = <String>{'و', 'and'};
const _half = <String>{'نیم', 'half'};
const _article = <String>{'a', 'an'};
const _minusWords = <String>{'منفی', 'minus', 'negative'};

/// «معادل»: what follows says the same amount again.
const _restatements = <String>{'معادل', 'یعنی', 'equals'};

/// Words that may stand before or after an amount without changing it.
const _fillers = <String>{
  'به', 'است',
  'مبلغ', 'فقط', 'حدود', 'حدودا', 'تقریبا', 'جمع', 'جمعا', 'کل', //
  'قیمت', 'تمام',
  'amount', 'total', 'sum', 'price', 'only', 'just', 'exactly', //
  'about', 'around', 'approx', 'approximately', 'roughly', 'the', 'of',
};

bool _isNumberWord(String w) =>
    _ones.containsKey(w) ||
    _tens.containsKey(w) ||
    _hundreds.containsKey(w) ||
    _scales.containsKey(w) ||
    _half.contains(w) ||
    w == _faHundred ||
    w == _enHundred;

// ----------------------------------------------------------- currency names

/// Everything people call each currency.
class _Names {
  _Names._(Iterable<Currency> currencies) {
    for (final c in currencies) {
      _addWords(_majors, c, [
        c.code,
        c.nameFa,
        c.nameEn,
        '${c.nameEn}s',
        c.unitFa,
        c.unitEn,
        c.unitPluralEn,
        // The bare noun: "dollar" may well be Canadian.
        c.nameFa.split(' ').first,
        c.unitFa.split(' ').first,
        c.nameEn.split(' ').last,
        c.unitEn.split(' ').last,
        c.unitPluralEn.split(' ').last,
        ...?_nicknames[c.code],
      ]);
      _addWords(_minors, c, [c.minorFa, c.minorEn, c.minorPluralEn]);
      _addSymbols(c, [c.symbol, ...?_nicknames[c.code]]);
    }
    _symbolList = symbols.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    _pieces = {
      ..._ones.keys,
      ..._tens.keys,
      ..._hundreds.keys,
      ..._scales.keys,
      ..._half,
      ..._and,
      _faHundred,
      for (final name in _majors.keys)
        if (name.length > 2 && !name.contains(' ')) name,
    }.where(_isPersian).toSet();
  }

  factory _Names.of(Iterable<Currency> currencies, Currency? fallback) {
    final own = [
      ...currencies,
      if (fallback != null) fallback,
    ].where((c) => !Currency.common.any((b) => identical(b, c))).toSet();
    return own.isEmpty ? _builtIn : _Names._({...own, ...Currency.common});
  }

  static final _Names _builtIn = _Names._(Currency.common);

  static const _nicknames = <String, List<String>>{
    'IRT': ['تومن', 'tuman', 'tumans'],
    'IRR': ['﷼', 'rls'],
    'USD': [r'us$'],
    'CAD': [r'$', r'c$'],
    'AUD': [r'$', r'au$'],
    'GBP': ['sterling', 'pound sterling', 'pounds sterling'],
    'AED': ['dhs', 'dh'],
    'SAR': ['sr'],
    'QAR': ['qr'],
    'TRY': ['tl', 'لیره'],
    'CNY': ['¥', 'rmb', 'renminbi'],
    'INR': ['rs'],
    'RUB': ['rouble', 'roubles'],
  };

  final Map<String, Set<Currency>> _majors = {};
  final Map<String, Set<Currency>> _minors = {};

  /// Names with a character that is not a letter: `$`, `د.إ`.
  final Map<String, Set<Currency>> symbols = {};
  late final List<String> _symbolList;

  /// What a run of Persian words typed without spaces can be made of.
  late final Set<String> _pieces;

  static final _wordsOnly = RegExp(r'^\p{L}+( \p{L}+)*$', unicode: true);

  void _addWords(
    Map<String, Set<Currency>> to,
    Currency c,
    List<String> names,
  ) {
    for (final name in names) {
      final key = _fold(name).trim();
      if (_wordsOnly.hasMatch(key)) (to[key] ??= {}).add(c);
    }
  }

  void _addSymbols(Currency c, List<String> names) {
    for (final name in names) {
      final key = _fold(name).trim();
      if (key.isEmpty) continue;
      if (_wordsOnly.hasMatch(key)) {
        (_majors[key] ??= {}).add(c);
      } else {
        (symbols[key] ??= {}).add(c);
      }
    }
  }

  String? symbolAt(String s, int i) {
    for (final symbol in _symbolList) {
      if (s.startsWith(symbol, i)) return symbol;
    }
    return null;
  }

  static bool _isPersian(String w) => w.codeUnitAt(0) >= 0x0600;

  bool knows(String w) =>
      !_isPersian(w) ||
      _pieces.contains(w) ||
      _majors.containsKey(w) ||
      _minors.containsKey(w) ||
      _fillers.contains(w) ||
      _minusWords.contains(w) ||
      _restatements.contains(w);

  /// Persian is often typed without spaces: «صدوپنجاه‌هزارتومان». Returns the
  /// words in [run], or [run] itself when it is something else.
  List<String> split(String run) {
    final dead = <int>{};
    List<String>? from(int start) {
      if (start == run.length) return const [];
      if (dead.contains(start)) return null;
      for (var end = run.length; end > start; end--) {
        final piece = run.substring(start, end);
        if (!_pieces.contains(piece)) continue;
        final rest = from(end);
        if (rest != null) return [piece, ...rest];
      }
      dead.add(start);
      return null;
    }

    return from(0) ?? [run];
  }

  /// The longest currency name at [i]: its length in tokens and what it may
  /// mean, as a main unit (dollar) and as a small one (cent).
  ({int length, Set<Currency> majors, Set<Currency> minors})? at(
    List<_Token> tokens,
    int i,
  ) {
    if (i >= tokens.length) return null;
    if (tokens[i].kind == _Kind.currency) {
      return (length: 1, majors: tokens[i].currencies, minors: const {});
    }
    for (var n = 4; n > 0; n--) {
      if (i + n > tokens.length) continue;
      final words = tokens.sublist(i, i + n);
      if (words.any((t) => t.kind != _Kind.word)) continue;
      final name = words.map((t) => t.text).join(' ');
      final majors = _majors[name];
      final minors = _minors[name];
      if (majors != null || minors != null) {
        return (length: n, majors: majors ?? const {}, minors: minors ?? {});
      }
    }
    return null;
  }
}

// ----------------------------------------------------------------- segments

/// One statement of the amount, cleared of filler words, with the currencies
/// it names.
class _Segment {
  _Segment._(this.tokens, this.named, this.namedByMinor, this.hasNumber);

  /// Returns `null` when the names in [all] contradict each other.
  static _Segment? scan(List<_Token> all, _Names names) {
    bool filler(_Token t) => t.kind == _Kind.word && _fillers.contains(t.text);
    var start = 0;
    var end = all.length;
    while (start < end && filler(all[start])) {
      start++;
    }
    while (end > start && filler(all[end - 1])) {
      end--;
    }
    final tokens = all.sublist(start, end);

    Set<Currency>? majors;
    Set<Currency>? minors;
    var hasNumber = false;
    var onlyNames = true;
    for (var i = 0; i < tokens.length;) {
      final t = tokens[i];
      final isNumber = t.kind == _Kind.number ||
          (t.kind == _Kind.word && _isNumberWord(t.text));
      final name = isNumber ? null : names.at(tokens, i);
      if (name == null) {
        hasNumber = hasNumber || isNumber;
        onlyNames = false;
        i++;
        continue;
      }
      // «درهم» is a currency of its own and the small unit of another.
      final small = majors != null &&
          majors.intersection(name.majors).isEmpty &&
          majors.intersection(name.minors).isNotEmpty;
      if (name.majors.isNotEmpty && !small) {
        majors = majors?.intersection(name.majors) ?? name.majors;
        if (majors.isEmpty) return null;
      } else {
        minors = minors?.intersection(name.minors) ?? name.minors;
        if (minors.isEmpty) return null;
      }
      i += name.length;
    }

    if (!hasNumber && !onlyNames) return null;

    var named = majors ?? minors;
    if (majors != null && minors != null) {
      named = majors.intersection(minors);
      if (named.isEmpty) return null;
    }
    return _Segment._(tokens, named, majors == null, hasNumber);
  }

  final List<_Token> tokens;

  /// The currencies this part may mean, or `null` when it names none.
  final Set<Currency>? named;

  /// Only a small unit was named: "50 cents".
  final bool namedByMinor;
  final bool hasNumber;
}

// ------------------------------------------------------------------ numbers

final BigInt _ten = BigInt.from(10);
BigInt _pow10(int e) => _ten.pow(e);

/// An exact decimal: [digits] / 10^[places].
class _Decimal implements Comparable<_Decimal> {
  const _Decimal(this.digits, [this.places = 0]);
  _Decimal.of(int value) : this(BigInt.from(value));

  static final _Decimal half = _Decimal(BigInt.from(5), 1);

  final BigInt digits;
  final int places;

  _Decimal shift(int exponent) => exponent <= places
      ? _Decimal(digits, places - exponent)
      : _Decimal(digits * _pow10(exponent - places));

  _Decimal operator +(_Decimal other) {
    final p = places > other.places ? places : other.places;
    return _Decimal(
      digits * _pow10(p - places) + other.digits * _pow10(p - other.places),
      p,
    );
  }

  /// This number as a whole, or `null` when it has a fraction.
  BigInt? get whole {
    final f = _pow10(places);
    return digits % f == BigInt.zero ? digits ~/ f : null;
  }

  @override
  int compareTo(_Decimal other) =>
      (digits * _pow10(other.places)).compareTo(other.digits * _pow10(places));
}

/// A finished part of a number: 2 million. After an [open] scale people drop
/// the next one, see [_Evaluator._number].
typedef _Part = ({_Decimal value, int exponent, bool open});

/// Works out the amount in one segment, now that its currency is known.
class _Evaluator {
  _Evaluator(
    this.tokens,
    this.names,
    this.currency,
    this.thousandsSeparator,
    this.decimalSeparator,
  );

  final List<_Token> tokens;
  final _Names names;
  final Currency currency;
  final String thousandsSeparator;
  final String decimalSeparator;
  int i = 0;

  bool get _done => i >= tokens.length;

  // An unclear spot asks [_other]. The text is then evaluated once per
  // combination of answers, one bit of [_answers] each.
  int _answers = 0;
  int _questions = 0;

  bool _other() => (_answers >> _questions++) & 1 == 1;

  /// Every amount the tokens can mean. Empty if one of the readings makes no
  /// sense: `12.345` dollars is not simply 12,345 dollars.
  List<Money> readings() {
    final found = <Money>[];
    var most = 0;
    for (_answers = 0; _answers < 1 << most || _answers == 0; _answers++) {
      i = 0;
      _questions = 0;
      final money = _run();
      if (money == null || _questions > 3) return const [];
      if (_questions > most) most = _questions;
      if (!found.contains(money)) found.add(money);
    }
    return found;
  }

  Money? _run() {
    var negative = false;
    // Before the number: sign and currency, in any order.
    while (!_done) {
      final t = tokens[i];
      if (t.kind == _Kind.minus ||
          (t.kind == _Kind.word && _minusWords.contains(t.text))) {
        if (negative) return null;
        negative = true;
        i++;
      } else if (_skipUnit(minor: false)) {
        continue;
      } else {
        break;
      }
    }

    final first = _number();
    if (first == null) return null;
    BigInt? minor;
    if (_skipUnit(minor: true)) {
      minor = first.whole; // "50 cents"
    } else {
      minor = first.shift(currency.decimals).whole;
      if (minor == null) return null;
      var named = false;
      while (_skipUnit(minor: false)) {
        named = true; // "1,200 $ USD"
      }
      if (named && !_done) {
        // "twelve dollars and five cents"
        if (_isWord(_and)) i++;
        final second = _number();
        if (second == null || !_skipUnit(minor: true)) return null;
        final cents = second.whole;
        if (cents == null || cents >= BigInt.from(currency.minorFactor)) {
          return null;
        }
        minor += cents;
      }
    }
    if (minor == null || !_done) return null;
    if (minor >= _pow10(_maxDigits + currency.decimals)) return null;
    return Money.fromBigInt(negative ? -minor : minor, currency);
  }

  static const int _maxDigits = 36;

  bool _isWord(Set<String> words, [int ahead = 0]) {
    final at = i + ahead;
    return at < tokens.length &&
        tokens[at].kind == _Kind.word &&
        words.contains(tokens[at].text);
  }

  /// Steps over a name of [currency] (or of its small unit).
  bool _skipUnit({required bool minor}) {
    if (_done) return false;
    final t = tokens[i];
    if (t.kind == _Kind.number || t.kind == _Kind.minus) return false;
    if (t.kind == _Kind.word && _isNumberWord(t.text)) return false;
    final name = names.at(tokens, i);
    if (name == null) return false;
    if (!(minor ? name.minors : name.majors).contains(currency)) return false;
    i += name.length;
    return true;
  }

  /// Whether the token [ahead] belongs to a number.
  bool _numberAhead(int ahead) {
    final at = i + ahead;
    if (at >= tokens.length) return false;
    final t = tokens[at];
    if (t.kind == _Kind.number) return true;
    if (t.kind != _Kind.word) return false;
    return _article.contains(t.text)
        ? _countableAhead(ahead + 1)
        : _isNumberWord(t.text);
  }

  /// "a" goes with hundred, half and the scales: "a million", not "a five".
  bool _countableAhead(int ahead) {
    final at = i + ahead;
    if (at >= tokens.length || tokens[at].kind != _Kind.word) return false;
    final w = tokens[at].text;
    return _half.contains(w) || w == _enHundred || _scales.containsKey(w);
  }

  /// "and half", "and a half".
  bool _halfAhead() =>
      _isWord(_half, 1) || (_isWord(_article, 1) && _isWord(_half, 2));

  /// Reads a number made of words, digits or both, e.g. «۲ میلیون و پانصد هزار».
  ///
  /// `done` holds the finished parts (2 million), `cur` the one being read
  /// (five hundred). A part must be smaller than the scale before it, so
  /// «دو هزار و سه هزار» is not a number.
  _Decimal? _number() {
    final done = <_Part>[];
    _Decimal? cur;
    var fromDigits = false; // cur was typed in digits
    var room = 3; // digits still free in cur: 3 = any, 0 = none
    var joined = false; // an "and" is waiting for its right-hand side
    var closed = false; // "and a half" ends the number

    bool put(int value, {required int needs, required int leaves}) {
      if (cur != null && (fromDigits || room < needs)) return false;
      cur = (cur ?? _Decimal.of(0)) + _Decimal.of(value);
      room = leaves;
      joined = false;
      return true;
    }

    while (!_done) {
      final t = tokens[i];
      final w = t.kind == _Kind.word ? t.text : null;

      if (w != null && _and.contains(w)) {
        if (joined || (cur == null && done.isEmpty)) return null;
        if (!_numberAhead(1)) break;
        // "2,000,000 and 500 thousand"
        if (cur != null && fromDigits && !_halfAhead()) {
          final n = cur!.whole;
          if (n == null || n == BigInt.zero) return null;
          var e = 0;
          while (n % _pow10(e + 3) == BigInt.zero) {
            e += 3;
          }
          if (e == 0 || done.isNotEmpty) return null;
          done.add((value: cur!, exponent: e, open: false));
          cur = null;
          fromDigits = false;
          room = 3;
        }
        joined = true;
        i++;
        continue;
      }

      if (w != null && _article.contains(w)) {
        // "a hundred", "half a million", "and a half"
        if (!_countableAhead(1)) return null;
        i++;
        continue;
      }

      if (t.kind != _Kind.number && (w == null || !_isNumberWord(w))) {
        if (w != null && _shortScales.containsKey(w)) {
          // "1.5m": only right after digits. "500T" may well mean Toman.
          if (cur == null || !fromDigits || closed || joined) return null;
          if (w == 't' &&
              (currency == Currency.irt || currency == Currency.irr)) {
            return null;
          }
          final e = _shortScales[w]!;
          if (!_close(done, cur!, e, open: true)) return null;
          cur = null;
          fromDigits = false;
          room = 3;
          i++;
          continue;
        }
        break;
      }
      if (closed) return null;

      if (t.kind == _Kind.number) {
        if (cur != null) return null;
        cur = _digits(t.text, scaled: _scaleAhead());
        if (cur == null) return null;
        fromDigits = true;
        joined = false;
      } else if (_half.contains(w)) {
        if (cur != null) {
          if (!joined || cur!.whole == null) return null;
          cur = cur! + _Decimal.half; // two and a half
          fromDigits = true;
        } else if (done.isEmpty) {
          cur = _Decimal.half; // half a million
          fromDigits = true;
        } else {
          // «دو میلیون و نیم»: half of the last scale. But "two thousand and a
          // half" may as well be 2,000.50.
          if (!joined || done.length > 1) return null;
          final e = done.last.exponent;
          final literal = w == 'half' && e < 6 && _other();
          done.add(
            (
              value: literal ? _Decimal.half : _Decimal.half.shift(e),
              exponent: 0,
              open: false,
            ),
          );
          closed = true;
        }
        joined = false;
      } else if (_ones.containsKey(w)) {
        final v = _ones[w]!;
        if (v == 0) {
          if (cur != null || done.isNotEmpty) return null;
          cur = _Decimal.of(0);
          fromDigits = true;
        } else if (!put(v, needs: v < 10 ? 1 : 2, leaves: 0)) {
          return null;
        }
      } else if (_tens.containsKey(w)) {
        if (!put(_tens[w]!, needs: 2, leaves: 1)) return null;
      } else if (_hundreds.containsKey(w)) {
        if (!put(_hundreds[w]!, needs: 3, leaves: 2)) return null;
      } else if (w == _faHundred || w == _enHundred) {
        if (cur == null) {
          if (!put(100, needs: 3, leaves: 2)) return null;
        } else {
          // «یکصد», "twenty-five hundred"
          final n = cur!.whole;
          final limit = BigInt.from(w == _faHundred ? 10 : 100);
          if (joined || n == null || n == BigInt.zero || n >= limit) {
            return null;
          }
          cur = cur!.shift(2);
          fromDigits = false;
          room = 2;
        }
      } else {
        final e = _scales[w]!;
        final open = e > 3 && !_strictScales.contains(w);
        if (cur != null) {
          if (joined || !_close(done, cur!, e, open: open)) return null;
        } else if (done.isEmpty || (joined && done.last.exponent > e)) {
          // «هزار تومان», «دو میلیون و هزار»
          done.add((value: _Decimal.of(1).shift(e), exponent: e, open: open));
        } else {
          // «صد هزار میلیارد»
          if (joined || done.last.exponent >= e) return null;
          if (!_close(done, null, e, open: open)) return null;
        }
        cur = null;
        fromDigits = false;
        room = 3;
        joined = false;
      }
      i++;
    }

    if (joined) return null;
    var total = cur;
    if (total != null && !_fits(done, total)) return null;
    if (total != null &&
        done.isNotEmpty &&
        done.last.open &&
        total.compareTo(_Decimal.of(1000)) < 0 &&
        !_other()) {
      // «دو میلیون و پانصد» is 2,000,500 in writing, but people say it for two
      // million five hundred *thousand*. "One crore fifty" works the same way.
      final e = done.last.exponent;
      total = total.shift(e == 7 ? 5 : (e == 5 ? 3 : e - 3));
      if (!_fits(done, total)) return null;
    }
    for (final part in done) {
      total = total == null ? part.value : total + part.value;
    }
    return total;
  }

  /// A part must be smaller than the scale of the part before it.
  static bool _fits(
    List<_Part> done,
    _Decimal value,
  ) =>
      done.isEmpty || value.compareTo(_Decimal(_pow10(done.last.exponent))) < 0;

  /// Applies the scale 10^[exponent] to [value] and to the smaller parts before
  /// it: «هزار و دویست میلیارد» is 1,200 billion.
  static bool _close(
    List<_Part> done,
    _Decimal? value,
    int exponent, {
    required bool open,
  }) {
    var sum = value;
    while (done.isNotEmpty && done.last.exponent < exponent) {
      if (sum != null && !_fits(done, sum)) return false;
      final part = done.removeLast().value;
      sum = sum == null ? part : sum + part;
    }
    if (sum == null) return false;
    final part = sum.shift(exponent);
    if (!_fits(done, part)) return false;
    done.add((value: part, exponent: exponent, open: open));
    return true;
  }

  bool _scaleAhead() {
    if (i + 1 >= tokens.length) return false;
    final t = tokens[i + 1];
    return t.kind == _Kind.word &&
        (_scales.containsKey(t.text) || _shortScales.containsKey(t.text));
  }

  /// Currencies whose own countries write 1.234,56.
  static const _dotGroups = <String>{'EUR', 'TRY', 'BRL'};

  /// Reads digits with separators. [scaled] tells that a scale word follows, so
  /// a long fraction is fine: `1.234 million`.
  _Decimal? _digits(String s, {required bool scaled}) {
    final runs = <String>[''];
    final seps = <String>[];
    for (var k = 0; k < s.length; k++) {
      if (_isDigit(s, k)) {
        runs.last += s[k];
      } else {
        seps.add(s[k]);
        runs.add('');
      }
    }
    if (runs.first.length > 1 && runs.first.startsWith('0')) {
      return null; // a phone or account number
    }
    if (seps.isEmpty) return _join(runs, false);

    final last = seps.last;
    final kinds = seps.toSet();
    final fraction = runs.last;
    final decimals = currency.decimals;
    // More digits than the currency has decimals cannot be a fraction of it.
    final tooLong = fraction.length > 2 && fraction.length > decimals;

    if (kinds.length > 1) {
      // 1,234.56: the last separator is the decimal point.
      final groups = seps.sublist(0, seps.length - 1);
      if (kinds.length > 2 || groups.contains(last)) return null;
      if (_onlyGroups(last) || groups.first == '٫') return null;
      if (!_grouped(runs.sublist(0, runs.length - 1))) return null;
      // 1,250.000 may be a slip of the finger.
      final slip = tooLong && !scaled && _grouped(runs) && _other();
      return _join(runs, !slip);
    }
    if (seps.length > 1 || _onlyGroups(last)) {
      return _grouped(runs) ? _join(runs, false) : null;
    }

    // One separator. 12.5 is a fraction; 1,250 and 1.250 need a closer look.
    if (!_grouped(runs)) {
      final odd = fraction.length == 3 && !runs.first.startsWith('0');
      return odd && decimals < 3 && !scaled ? null : _join(runs, true);
    }
    // Digits in threes: groups, or a fraction with a digit too many?
    if (last == thousandsSeparator ||
        (last == ',' && decimalSeparator != ',')) {
      return _join(runs, false);
    }
    final isPoint = last == decimalSeparator || last == '٫';
    if (isPoint && (decimals >= 3 || last == '٫' && scaled)) {
      return _join(runs, true);
    }
    if (last != '٫' && last != ',') {
      final byDots = decimals == 0 || _dotGroups.contains(currency.code);
      if (byDots && !scaled) return _join(runs, false); // 250.000 Toman
      if (!byDots && scaled) return _join(runs, true); // $1.250 million
    }
    return _join(runs, !_other());
  }

  static bool _onlyGroups(String sep) =>
      sep == '٬' || sep == "'" || sep == '_' || sep == ' ';

  /// Whether [runs] are digit groups: 1 250 000, or 12 34 567 as in India.
  static bool _grouped(List<String> runs) {
    if (runs.length == 1) return true;
    if (runs.first.length > 3 || runs.first.startsWith('0')) return false;
    if (runs.last.length != 3) return false;
    final middle = runs.sublist(1, runs.length - 1);
    return middle.every((r) => r.length == 3) ||
        (runs.first.length < 3 && middle.every((r) => r.length == 2));
  }

  static _Decimal _join(List<String> runs, bool fraction) => _Decimal(
        BigInt.parse(runs.join()),
        fraction ? runs.last.length : 0,
      );
}
