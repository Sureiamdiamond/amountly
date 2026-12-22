<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/banner.png" alt="Amountly: Money, in words. Type an amount, see it spelled out." width="100%">
</p>

<p align="center">
  <a href="https://pub.dev/packages/amountly"><img src="https://img.shields.io/pub/v/amountly?logo=dart&color=0175C2" alt="pub version"></a>
  <a href="https://pub.dev/packages/amountly/score"><img src="https://img.shields.io/pub/points/amountly?logo=dart&color=0175C2" alt="pub points"></a>
  <a href="https://pub.dev/packages/amountly"><img src="https://img.shields.io/pub/likes/amountly?logo=dart&color=0175C2" alt="likes"></a>
  <a href="https://github.com/Sureiamdiamond/amountly/actions/workflows/ci.yaml"><img src="https://github.com/Sureiamdiamond/amountly/actions/workflows/ci.yaml/badge.svg" alt="CI"></a>
  <a href="https://github.com/Sureiamdiamond/amountly/stargazers"><img src="https://img.shields.io/github/stars/Sureiamdiamond/amountly?style=flat&logo=github" alt="GitHub stars"></a>
  <a href="https://github.com/Sureiamdiamond/amountly/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT"></a>
  <img src="https://img.shields.io/badge/Flutter-3.19%2B-02569B?logo=flutter" alt="Flutter 3.19+">
  <img src="https://img.shields.io/badge/platforms-android%20%7C%20ios%20%7C%20web%20%7C%20desktop-lightgrey" alt="platforms">
</p>

<p align="center">
  <a href="https://sureiamdiamond.github.io/amountly/"><b>▶ Live demo</b></a> &nbsp;·&nbsp;
  <a href="#quick-start">Quick start</a> &nbsp;·&nbsp;
  <a href="#features">Features</a> &nbsp;·&nbsp;
  <a href="https://pub.dev/documentation/amountly/latest/">API docs</a> &nbsp;·&nbsp;
  <a href="https://github.com/Sureiamdiamond/amountly/blob/main/README.fa.md">فارسی</a>
</p>

---

**Amountly** is a money input for Flutter that **spells the amount out as you
type**, in English or Persian. Under the number the user reads "one million two
hundred fifty thousand dollars", so a typo like an extra zero is caught before
it becomes a wrong payment.

It works the other way round, too: write "two and a half million", `1.5m`, or
paste «25,000,000 ریال» from a message, and get the amount.
[More about smart input](#smart-input-write-it-your-way).

<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_en.gif" alt="Typing an amount and watching it spelled out" width="330">
  &nbsp;&nbsp;
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_en.gif" alt="Writing an amount in words, in a short form or pasting it, and getting the number" width="330">
</p>

## Why Amountly

<table>
  <tr>
    <td width="33%" valign="top"><b>🛡 Fewer costly typos</b><br>The amount in words sits right under the number, the same safety net banks print on cheques.</td>
    <td width="33%" valign="top"><b>🔢 No float errors</b><br>Money is stored as whole minor units (cents, fils, rials), so sums are always exact.</td>
    <td width="33%" valign="top"><b>🌍 Persian ready</b><br>Persian words and digits on screen, clean Latin digits to your API.</td>
  </tr>
</table>

## Features

| Feature | What you get |
| --- | --- |
| **23 currencies** | USD, EUR, GBP, AED, TRY, CAD, AUD, CHF, JPY, CNY, INR, SAR, QAR, KWD, IQD, RUB, AFN, PKR, BRL, KRW, SEK and Iranian Toman/Rial. Add your own with `Currency(...)`. |
| **Words in 2 languages** | English or Persian, with the right minor units (cents, pence, fils, kuruş...) and plurals (`one penny`, `two pence`). |
| **Currency picker** | Bottom sheet with search, built into the field. |
| **Real decimals** | 2 for USD, 0 for JPY and Toman, 3 for KWD. |
| **Smart input** | Type, paste or dictate `half a million`, `1.5m`, `1.234,56 €`, «دو میلیون و نیم». Two possible meanings? It asks instead of guessing. |
| **Suggestions** | `15` offers 15K, 150K and 1.5M while you type. |
| **Clean typing** | Thousands separators, caret stays on the digit you edit, accepts Latin, Persian and Arabic-Indic digits. |
| **Latin to the API** | `controller.apiValue`, `Money.toApiString()` and digit formatters for any text field. |
| **Validation** | required / min / max, `MoneyValidators`, quick-add chips, translatable messages. |
| **Pure Dart core** | `Money`, `NumberToWords` and `AmountFormat` work anywhere: receipts, PDFs, SMS. |

## Gallery

<table>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/english_usd.png" width="260"><br><sub>English / USD</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/persian_toman.png" width="260"><br><sub>Persian / Toman</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/pound_pence.png" width="260"><br><sub>GBP with pence</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/validation.png" width="260"><br><sub>min / max validation</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/api_payload.png" width="260"><br><sub>Persian on screen, Latin to the API</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/currency_picker.png" width="260"><br><sub>Currency picker with search</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_words.png" width="260"><br><sub>Smart input: "two million and a half"</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_paste.png" width="260"><br><sub>Pasted Rial, converted to Toman</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_ask.png" width="260"><br><sub>Two meanings: it asks</sub></td>
  </tr>
</table>

## Smart input: write it your way

People do not count zeros, they say "two and a half million". With `smartInput`
the field understands that, and shows how it reads the text while you type:

```dart
MoneyWordsField(
  smartInput: true,
  keyboardType: TextInputType.text, // letters and the microphone key on phones
)
```

| In the field | Becomes |
| --- | --- |
| `two and a half million` | 2,500,000 |
| `twelve dollars and five cents` | 12.05 |
| `1.5m`, `500k`, `2bn`, `3 lakh` | 1,500,000 and so on |
| `1.234,56 €`, `$1,234.56`, `1 234 567` | the number, in the currency it names |
| `100 (one hundred) dollars` | 100, because digits and words agree |
| `دو میلیون و نیم` | 2,500,000 Toman |
| `25,000,000 ریال` | 2,500,000 in a Toman field, with a line that says so |

The text turns into digits when you leave the field, press done, or paste.

**When in doubt, it asks.** `12.500` dollars can be 12.50 or 12,500. «دو میلیون و
پانصد» is 2,000,500 on a cheque but 2,500,000 when people say it. The field
offers both and waits for an answer. Text that is not an amount is a validation
error, and the value stays `null`.

`smartInput` is off by default. Without `keyboardType` phones show a number pad,
and smart input takes care of what is pasted.

### Speech, messages, the clipboard

```dart
// any text you already have, for example from a speech recognition package
controller.readText('دو میلیون و نیم');  // true, the field shows 2,500,000

// or without a field
AmountReader.read('half a million', currency: Currency.usd);  // 500,000.00 USD
AmountReader.read('25,000,000 ریال', currency: Currency.irt); // 2,500,000 IRT
AmountReader.read('12.500', currency: Currency.usd);          // null, unclear
AmountReader.readings('12.500', fallback: Currency.usd);
// [12.50 USD, 12,500.00 USD]
```

### Suggestions while typing

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/suggest_en.gif" alt="Typing 25 and choosing 250K" width="330"></p>

```dart
MoneyWordsField(
  showSuggestions: true,
  quickAmounts: const [100000, 500000, 1000000], // what is usual in your app
)
```

They respect `min` and `max`. For a field of your own there is
`AmountSuggestions.of(money)`.

## Examples

Every feature, with a GIF and the code behind it. The [live demo](https://sureiamdiamond.github.io/amountly/) has all of them on one page.

### 1. Type, see it spelled out

The amount is written in words under the number as you type.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_en.gif" alt="1. Type, see it spelled out" width="330"></p>

```dart
MoneyWordsField(
  language: WordsLanguage.en,
  onChanged: (money) => print(money),
)
```

### 2. Persian words and Toman

Persian words and digits, right-to-left, with Toman and Rial.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_fa.gif" alt="2. Persian words and Toman" width="330"></p>

```dart
MoneyWordsField(
  language: WordsLanguage.fa,
  initialCurrency: Currency.irt,
)
```

### 3. Switch currency

Amounts convert with your own exchange rates.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/currency.gif" alt="3. Switch currency" width="330"></p>

```dart
final controller = MoneyFieldController(
  exchangeRate: (from, to) => myRates.lookup(from.code, to.code),
);
MoneyWordsField(controller: controller)
```

### 4. Validation

Required, min, max and your own rules.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/validation.gif" alt="4. Validation" width="330"></p>

```dart
MoneyWordsField(
  isRequired: true,
  min: Currency.usd.of(10),
  max: Currency.usd.of(5000),
  validator: MoneyValidators.multipleOf(500, 'Use a multiple of 5'),
)
```

### 5. Persian on screen, Latin to the API

The controller always gives clean Latin values.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/api.gif" alt="5. Persian on screen, Latin to the API" width="330"></p>

```dart
controller.apiValue; // "1250000"
controller.toJson();
```

### 6. Huge amounts stay exact

`maxDigits` defaults to 12 and can go up to 36; amounts are `BigInt` inside.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/large.gif" alt="6. Huge amounts stay exact" width="330"></p>

```dart
MoneyWordsField(maxDigits: 20)
controller.minorBig; // BigInt, exact on web and mobile
```

### 7. Persian digits as you type

Latin digits typed on any keyboard show up as Persian digits.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/digits.gif" alt="7. Persian digits as you type" width="330"></p>

```dart
MoneyWordsField(language: WordsLanguage.fa)
// or on any TextField:
TextField(inputFormatters: const [PersianDigitsInputFormatter()])
```

## Quick start

### Install

```yaml
dependencies:
  amountly: ^1.6.0
```

### Usage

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
| `smartInput` | `false` | Words, short forms and pasted text, see [above](#smart-input-write-it-your-way) |
| `showSuggestions` | `false` | Likely amounts as chips while typing |
| `quickAmounts` | per currency | Major units; `[]` hides chips |
| `min`, `max` | `null` | `Money` |
| `isRequired` | `false` | |
| `messages` | `MoneyFieldMessages.fa/en` | Translate everything |
| `thousandsSeparator`, `decimalSeparator` | `,` and `.` | Single characters |
| `maxDigits` | `12` | Integer digits the user can type; raise it up to 36 |
| `showWords`, `showCurrencyPicker` | `true` | |
| `keyboardType`, `textInputAction`, `onSubmitted` | number pad | As on a `TextField`; `onSubmitted` gets the `Money` |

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

### Words under your own field

Already have a `TextField` (with your own decoration, validation and form
binding)? Keep it and add the words line under it:

```dart
final controller = TextEditingController();

Column(children: [
  TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    // Persian/Arabic digits become Latin as the user types, no keyboard switch.
    inputFormatters: const [LatinDigitsInputFormatter()],
  ),
  AmountWordsText(
    controller: controller,
    currency: Currency.irt,
    language: WordsLanguage.fa,
  ),
]);
```

No widget at all? `AmountWords.fromText('۱۲۳٬۰۰۰', currency: Currency.irt)`
returns the words as a `String` (or `null` when there are no digits).

### Field in Rial, words in Toman

Banking apps often take Rial but read the amount in Toman. Keep the field in
one currency and let the words use another:

```dart
AmountWordsText(
  controller: controller,
  currency: Currency.irr,        // what the field holds
  wordsCurrency: Currency.irt,   // what the words say
  nullIfZero: true,              // nothing instead of «صفر تومان»
)

AmountWords.fromText(text, currency: Currency.irr, wordsCurrency: Currency.irt);
```

Persian writes 1,000 as «هزار» by default. Pass
`omitOneBeforeThousand: false` for «یک هزار».
To compare a field with a stored value, ignoring digits and separators, use
`AmountFormat.valuesEqual(a, b)`. `LatinDigitsInputFormatter` leaves `.` and
`,` alone unless you pass `separators: true`.

### Prefix and short numbers

```dart
AmountWordsText(controller: c, currency: Currency.irt, prefix: 'معادل: ');

AmountFormat.abbreviate(1500000);                  // ۱٫۵ میلیون
AmountFormat.abbreviate(1500000, persian: false);  // 1.5M
```

### Cheque style, MoneyText and scale chip

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/cheque.gif" width="320" alt="Cheque style, scale chip and MoneyText"></p>

```dart
// words closed like on a cheque: «فقط صد هزار تومان»
MoneyWordsField(chequeStyle: true, showScale: true);   // + «۱٫۵ میلیون» chip

// read-only view for lists and receipts
MoneyText(
  const Money(1500000, Currency.irt),
  showWords: true,
  chequeStyle: true,
);
```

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

## Large amounts

`Money` and the field never lose a digit, even beyond 2^53 − 1 (the largest
integer JavaScript represents exactly). Use the `BigInt` accessors for huge
values; the `int` ones keep working for everyday amounts:

```dart
MoneyWordsField(maxDigits: 20, controller: controller);   // default is 12

controller.minorBig;                  // BigInt, always exact
controller.minor;                     // int; throws StateError beyond 2^53 - 1
Money.fromBigInt(BigInt.parse('1234567890123456789012'), Currency.usd);
NumberToWords.convertBig(BigInt.parse('1000000000000000000000'),
    language: WordsLanguage.en);      // one sextillion
```

## Notes

- Amounts are held as `BigInt` internally, so they stay exact on every platform. Dart's `int` is 64-bit on Android, iOS and desktop but only exact up to 2^53 − 1 on the web (it is a JavaScript number there), so a plain `int` would give different results for huge amounts.
- Words go up to 36 digits (decillions). `maxDigits` defaults to 12; set `maxDigits: 20` (up to 36) when you need more.
- English currency names follow common usage (`one Kuwaiti dinar`,
  `two reais`). Open an issue if a name should change.
- The example app bundles the Vazirmatn font (SIL OFL 1.1). Use a good
  Persian font in your own app, too.

## Contributing

- **An amount is read or spelled wrong?**
  [Send the text and what it should be](https://github.com/Sureiamdiamond/amountly/issues/new?template=wrong_amount.yml).
- **Found a bug, or have an idea?** [Open an issue](https://github.com/Sureiamdiamond/amountly/issues/new/choose).
- **Want to change the code?** The
  [contributing guide](https://github.com/Sureiamdiamond/amountly/blob/main/.github/CONTRIBUTING.md)
  shows how to run the tests, add a currency or teach it a new word.

If Amountly saves you time, a ⭐ on [GitHub](https://github.com/Sureiamdiamond/amountly) or a 👍 on
[pub.dev](https://pub.dev/packages/amountly) helps other developers find it.

## License

MIT © Seyed Parsa Banitaba
