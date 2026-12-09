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
