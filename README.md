<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/icon/icon-512.png" alt="Amountly" width="120">
</p>

<h1 align="center">Amountly</h1>
<p align="center"><i>Money input that says the amount out loud, in words.</i></p>

[فارسی](README.fa.md)

<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_en.gif" alt="Typing an amount and watching it spelled out" width="330">
  &nbsp;&nbsp;
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_fa.gif" alt="Persian: Toman amount spelled out in Persian words" width="330">
</p>

<p align="center">
  <a href="https://sureiamdiamond.github.io/amountly/"><b>▶ Live demo (runs in your browser)</b></a>
</p>

<p align="center">
  <a href="https://github.com/Sureiamdiamond/amountly/actions/workflows/ci.yaml"><img src="https://github.com/Sureiamdiamond/amountly/actions/workflows/ci.yaml/badge.svg" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT"></a>
  <img src="https://img.shields.io/badge/Flutter-3.19%2B-02569B?logo=flutter" alt="Flutter 3.19+">
  <img src="https://img.shields.io/badge/currencies-23-brightgreen" alt="23 currencies">
  <img src="https://img.shields.io/badge/platforms-android%20%7C%20ios%20%7C%20web%20%7C%20desktop-lightgrey" alt="platforms">
</p>

A money input that **spells the amount out as you type**, in English or
Persian. Users see "one million two hundred fifty thousand dollars" right under
the number, so a typo like an extra zero is caught before it becomes a wrong
payment.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/english_usd.png" width="260"><br><sub>English / USD</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/persian_toman.png" width="260"><br><sub>Persian / Toman</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/pound_pence.png" width="260"><br><sub>GBP with pence</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/validation.png" width="260"><br><sub>min / max validation</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/api_payload.png" width="260"><br><sub>Persian on screen, Latin to the API</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/currency_picker.png" width="260"><br><sub>Currency picker with search</sub></td>
  </tr>
</table>

## Features

- 23 built-in currencies: USD, EUR, GBP, AED, TRY, CAD, AUD, CHF, JPY, CNY,
  INR, SAR, QAR, KWD, IQD, RUB, AFN, PKR, BRL, KRW, SEK and the Iranian
  Toman/Rial. Add your own with `Currency(...)`.
- Amount in words in **English or Persian**, with the right minor units
  (cents, pence, fils, kuruş...) and plurals (`one penny`, `two pence`).
- Currency picker (bottom sheet with search) inside the field.
- Real decimals per currency: 2 for USD, 0 for JPY and Toman, 3 for KWD.
- Money is stored as whole **minor units** – no floating-point errors.
- Thousands separators, optional Persian digits, caret stays on the digit
  you were editing. Accepts Latin, Persian and Arabic-Indic digits.
- **Persian digits on screen, Latin digits to the API**: `controller.apiValue`,
  `Money.toApiString()` and digit formatters for any text field.
- Quick-add chips, required / min / max validation, bring your own live
  exchange rates, fully translatable messages.
- Pure-Dart `NumberToWords`, `Money` and `AmountFormat` you can use anywhere.

## Install

```yaml
dependencies:
  amountly: ^1.0.0
```

## Usage

```dart
import 'package:amountly/amountly.dart';

MoneyWordsField(
  initialCurrency: Currency.usd,
  currencies: [Currency.usd, Currency.eur, Currency.gbp, Currency.aed],
  language: WordsLanguage.en,
  isRequired: true,
  min: Currency.usd.of(1),
  max: Currency.usd.of(10000),
  onChanged: (Money? money) => print(money),   // 1234.50 USD
)
```

With a controller:

```dart
final controller = MoneyFieldController(currency: Currency.irt);

MoneyWordsField(controller: controller, language: WordsLanguage.fa);

controller.money;   // Money(minor, currency) or null
controller.minor;   // 123450  (cents)
controller.currency = Currency.irr; // converts Toman → Rial exactly
```

### Spelling amounts without the widget

```dart
const m = Money(12345, Currency.usd);
m.toWords(language: WordsLanguage.en);
// one hundred twenty-three dollars and forty-five cents
m.toWords(language: WordsLanguage.fa);
// صد و بیست و سه دلار و چهل و پنج سنت

NumberToWords.convert(105, language: WordsLanguage.en, britishAnd: true);
// one hundred and five

Currency.usd.of(12.34);                  // Money(1234, USD)
Currency.byCode('eur');                  // Currency.eur
```

### Currency switching and exchange rates

Switching currency converts the amount:

| From → To | Result |
| --- | --- |
| Toman ⇄ Rial | exact (1 Toman = 10 Rial) |
| anything else, `exchangeRate` given | amount × rate |
| anything else, no rate | the **number is kept** (100 USD → 100 EUR) |

```dart
MoneyWordsField(
  exchangeRate: (from, to) => myRates.lookup(from.code, to.code), // double?
)
```

A `min`/`max` given in another currency is converted the same way; if no rate
is available the limit is ignored for that currency.

### Options

| Option | Default | Notes |
| --- | --- | --- |
| `currencies` | `Currency.common` | List shown in the picker; one entry hides the picker |
| `language` | app locale | `fa` → Persian, else English; also picks default messages, label and text direction |
| `persianDigits` | follows `language` | |
| `britishAnd` | `false` | `one hundred and five` |
| `quickAmounts` | per currency | Major units; `[]` hides chips |
| `min`, `max` | `null` | `Money` |
| `isRequired` | `false` | |
| `messages` | `MoneyFieldMessages.fa/en` | Translate everything |
| `thousandsSeparator`, `decimalSeparator` | `,` and `.` | Single characters |
| `maxDigits` | `12` | Integer digits, up to 14 (safe on web) |
| `showWords`, `showCurrencyPicker` | `true` | |

## Persian digits on screen, Latin digits to the API

Most backends cannot parse `۱٬۲۵۰٬۰۰۰`. The field can show Persian digits and
separators while you send clean Latin text:

```dart
final controller = MoneyFieldController(currency: Currency.irt);

MoneyWordsField(controller: controller, language: WordsLanguage.fa);
// the user sees: ۱,۲۵۰,۰۰۰   تومان

controller.apiValue;   // "1250000"      Latin digits, no separators
controller.toJson();   // {amount: 1250000, minor: 1250000, currency: IRT, decimals: 0}
controller.minor;      // 1250000        int, the safest thing to send
```

`Money` has the same helpers, and `Money.tryParse` reads any digits back:

```dart
Money(123450, Currency.usd).toApiString();   // "1234.50"
Money.tryParse('۱٬۲۳۴٫۵', Currency.usd);      // 1234.50 USD
```

For ordinary text fields (phone, national id, OTP) and any string:

```dart
TextField(
  controller: phone,
  inputFormatters: const [PersianDigitsInputFormatter()], // shows ۰۹۱۲...
);
phone.latinText;               // "0912..." for the API

LatinDigitsInputFormatter();   // or force Latin digits while typing
'۱۲۳'.latinDigits;             // "123"
'123'.persianDigits;           // "۱۲۳"
Digits.toLatin('۱٬۲۵۰٫۵۰');     // "1,250.50"
```

## Use it without the widget

`Money` also works for receipts, PDFs and SMS, and does arithmetic safely in
minor units (no floating point):

```dart
final total = Money(1050, Currency.usd) + Money(250, Currency.usd);
total.toWords(language: WordsLanguage.en);
// thirteen dollars

Money(2500000, Currency.irt).toWords();
// دو میلیون و پانصد هزار تومان
```

Comparisons (`<`, `>=`, `compareTo`) and `+`, `-`, `* int` need the same
currency; mixing currencies throws, so use `convertTo` first.

### Validators

```dart
MoneyWordsField(
  initialCurrency: Currency.irt,
  validator: MoneyValidators.all([
    MoneyValidators.required('Enter an amount'),
    MoneyValidators.multipleOf(1000, 'Use a multiple of 1,000'),
    MoneyValidators.range(
      Money(10000, Currency.irt),
      Money(5000000, Currency.irt),
      'Between 10,000 and 5,000,000',
    ),
  ]),
)
```

## Notes

- Words support values up to 2^53 − 1 (9,007,199,254,740,991), the largest integer every platform, including the web, represents exactly.
- English currency names follow common usage (`one Kuwaiti dinar`,
  `two reais`). Open an issue if a name should change.
- The example app bundles the Vazirmatn font (SIL OFL 1.1). Use a good
  Persian font in your own app, too.

## License

MIT.
