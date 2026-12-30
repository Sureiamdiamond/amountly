## 1.8.0

- `allowNegative` on `MoneyWordsField` and `MoneyFieldController`: a leading
  minus sign is accepted (`-5,000`), and smart input reads `منفی پنج` and
  `minus five`. Off by default, so nothing changes unless you turn it on.
- `MoneyTotal`: `[…].total(Currency.usd)` adds a list of amounts, converting
  other currencies with an `ExchangeRate` (Toman and Rial need none) and
  throwing an `ArgumentError` when there is no rate. An empty list is zero.
  Show the sum in words with `MoneyText(sum, showWords: true)` or
  `sum.toWords()`.
- A negative amount in Persian keeps its minus sign on the left of the number,
  in the field and in `MoneyText`.
- README and GIFs for both additions.

## 1.7.0

- Smart input understands everyday phrasing: `ربع میلیون` (a quarter of a
  million), `سه چهارم میلیون`, `۲۵۰ هزار ت`, `۵ میل`, `۱۰ همت` (a trillion),
  `به مبلغ … تومان`, and misspellings such as `سی صد هزار`. In English:
  `5 grand`, `20 bucks`, `1.5 mil`, `99¢`, `2½ million`, `one point five
  million`, `a quarter million`.
- A short `تومن` alone, such as `دو تومن`, is asked about: it can mean 2 toman
  or 2,000 toman, so `AmountReader.read` gives `null` and the field offers both.
- `homepage` points to the live demo.

## 1.6.1

- Docs: a GIF for every feature, in English and in Persian. The README has all
  18 in one gallery, and each one again next to its code.
- Docs: `readText` and `AmountReader` take a text that is an amount. They do not
  search a whole message for one.
- A smaller download: pictures that only the README shows stay on GitHub.

## 1.6.0

- New `smartInput` on `MoneyWordsField`: write amounts the way people do.
  `half a million`, `1.5m`, `1.234,56 €`, «دو میلیون و نیم» or a pasted
  «25,000,000 ریال» (converted to Toman, with a line that says so) become the
  amount. Text with two possible meanings offers both to choose from, and text
  that is not an amount is a validation error. Off by default.
- New `AmountReader`, the same without a widget: `read` gives the amount or
  `null`, `readings` everything a text can mean. It understands the words
  `NumberToWords` writes, in both languages, for all 23 currencies.
- New `showSuggestions` on `MoneyWordsField`, and `AmountSuggestions`: `15`
  offers «۱۵ هزار», «۱۵۰ هزار» and «۱٫۵ میلیون» while typing.
- `MoneyFieldController`: new `readText` (speech, messages, the clipboard),
  `setMoney` and `convertedFrom`. `clear()` now always notifies.
- `MoneyWordsField`: new `keyboardType`, `textInputAction` and `onSubmitted`.
- `MoneyFieldMessages`: new optional `unreadable` and `whichOne`.
- Docs: sharper screenshots, and the GIFs are no longer cut off at the bottom.

## 1.5.1

- Docs: animated demo of cheque style, the scale chip and `MoneyText` in the
  README and on pub.dev; the example app has a matching card.

## 1.5.0

- New `MoneyText`: a read-only view of a `Money` (number, currency, optional
  words) for lists, receipts and confirmation screens.
- New `chequeStyle` (`MoneyWordsField`, `AmountWordsText`, `MoneyText`,
  `AmountWords.fromText`, `Money.toWords`): words closed like on a cheque,
  «فقط … تومان» / `… only`.
- New `showScale` on `MoneyWordsField`: a small chip with the size of the
  amount («۱٫۵ میلیون», `1.5M`) next to the words.

## 1.4.0

- `AmountWordsText` gets `prefix` and `suffix` (`prefix: 'معادل: '`).
- New `AmountFormat.abbreviate` / `abbreviateBig`: `1500000` → `۱٫۵ میلیون` or
  `1.5M`.

## 1.3.0

- `AmountWords.fromText` and `AmountWordsText` get `wordsCurrency` (field in
  Rial, words in Toman), `rate`, `nullIfZero` and `omitOneBeforeThousand`.
- New `AmountFormat.valuesEqual` to compare a field and a stored value
  without fighting over digits and separators.
- **Changed:** `LatinDigitsInputFormatter(separators:)` now defaults to
  `false`, so free-text fields (addresses) keep their `.` and `,`. Pass
  `separators: true` for amount fields.
- `/` is documented as a decimal separator (Persian keyboard).

## 1.2.1

- Add the author website as the package homepage.

## 1.2.0

- New `AmountWordsText`: shows the amount in words under any existing text field.
- New `AmountWords.fromText`: spells the amount in a piece of text without any
  widget (works with Persian and Latin digits).

## 1.1.2

- New all-in-one mobile live demo and a GIF plus code example for every feature.

## 1.1.1

- Silence the Flutter `material.dart` deprecation notice (Material moved to
  the `material_ui` package) so static analysis stays clean. No behaviour change.
- README links to the Persian README and the license are now absolute, so they
  work on pub.dev too.

## 1.1.0

- **Exact on every platform:** amounts are now held as `BigInt` internally.
  Dart's `int` is only exact up to 2^53 - 1 on the web, so large amounts could
  differ between web and Android/iOS. They no longer do.
- `maxDigits` can be raised up to 36 (default stays 12). Words are spelled out
  up to 36 digits (decillions).
- New `BigInt` APIs: `Money.fromBigInt`, `Money.minorBig`, `Money.majorBig`,
  `MoneyFieldController.minorBig` / `addBig`, `NumberToWords.convertBig`,
  `AmountFormat.parseMinorBig` / `formatBig`, `convertMinorBig`,
  `Currency.ofMinorBig`.
- Existing `int` APIs still work. `Money.minor` and `controller.minor` throw a
  `StateError` for amounts beyond 2^53 - 1 (use `minorBig`); `toJson()['minor']`
  is a string for such amounts.
- `NumberToWords.maxSupported` is deprecated (see `maxSupportedBig`).

## 1.0.1

- New package page: banner, badges, feature table and gallery in the README
  (English and Persian). No code changes.

## 1.0.0

Amountly is the new name of `money_words_field` (pub.dev packages cannot be
renamed, so this is a new package). It contains everything from
`money_words_field` 0.3.0 below. Migrate with:

```yaml
dependencies:
  amountly: ^1.0.0
```

```dart
import 'package:amountly/amountly.dart';
```

The classes keep their names (`MoneyWordsField`, `Money`, `Currency` ...).

## 0.3.0 (as money_words_field)

- `Money` arithmetic and comparison: `+`, `-`, `*` (whole factor), unary `-`,
  `<`, `<=`, `>`, `>=`, `compareTo`, `abs()`, `isZero`, `isNegative` and
  `Money.zero(currency)`. Mixing currencies throws an `ArgumentError`.
- `Money.toWords()`: spell an amount out anywhere (receipts, PDFs, SMS),
  without the widget.
- `MoneyValidators`: `required`, `min`, `max`, `range`, `multipleOf`,
  `positive` and `all([...])` for the field's `validator`.
- **Web support fix:** the package now compiles for the web. The largest
  amount that can be spelled out is now 2^53 − 1 (9,007,199,254,740,991)
  instead of 10^18 − 1, which JavaScript cannot represent exactly.
- Fixed the preview image of the API example (the JSON was drawn as boxes).
- Live web demo on GitHub Pages: https://sureiamdiamond.github.io/amountly/
- Lint clean-ups.

## 0.2.0 (as money_words_field)

- Persian digits for the UI, Latin digits for the API:
  - `Money.toApiString()`, `Money.toJson()` and `Money.tryParse()`.
  - `MoneyFieldController.apiValue` and `toJson()` (always Latin digits, no
    separators, whatever the field displays).
  - `Digits.toLatin` / `Digits.toPersian` and the `.latinDigits` /
    `.persianDigits` string getters (pure Dart).
  - `LatinDigitsInputFormatter`, `PersianDigitsInputFormatter` and
    `TextEditingController.latinText` for ordinary text fields.

## 0.1.0 (as money_words_field)

- Initial release.
- `MoneyWordsField`: amount in words (English/Persian), currency picker,
  decimals, quick-add chips, required/min/max validation.
- 23 built-in currencies, custom currencies, optional exchange rates.
- `MoneyFieldController`, `AmountInputFormatter`, `MoneyFieldMessages`.
- Pure-Dart `NumberToWords`, `Money`, `Currency`, `AmountFormat`.
