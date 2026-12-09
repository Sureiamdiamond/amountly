## 0.3.0

- `Money` arithmetic and comparison: `+`, `-`, `*` (whole factor), unary `-`,
  `<`, `<=`, `>`, `>=`, `compareTo`, `abs()`, `isZero`, `isNegative` and
  `Money.zero(currency)`. Mixing currencies throws an `ArgumentError`.
- `Money.toWords()`: spell an amount out anywhere (receipts, PDFs, SMS),
  without the widget.
- `MoneyValidators`: `required`, `min`, `max`, `range`, `multipleOf`,
  `positive` and `all([...])` for the field's `validator`.
- Fixed the preview image of the API example (the JSON was drawn as boxes).
- Lint clean-ups.

## 0.2.0

- Persian digits for the UI, Latin digits for the API:
  - `Money.toApiString()`, `Money.toJson()` and `Money.tryParse()`.
  - `MoneyFieldController.apiValue` and `toJson()` (always Latin digits, no
    separators, whatever the field displays).
  - `Digits.toLatin` / `Digits.toPersian` and the `.latinDigits` /
    `.persianDigits` string getters (pure Dart).
  - `LatinDigitsInputFormatter`, `PersianDigitsInputFormatter` and
    `TextEditingController.latinText` for ordinary text fields.

## 0.1.0

- Initial release.
- `MoneyWordsField`: amount in words (English/Persian), currency picker,
  decimals, quick-add chips, required/min/max validation.
- 23 built-in currencies, custom currencies, optional exchange rates.
- `MoneyFieldController`, `AmountInputFormatter`, `MoneyFieldMessages`.
- Pure-Dart `NumberToWords`, `Money`, `Currency`, `AmountFormat`.
