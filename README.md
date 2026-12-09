# money_words_field

[فارسی](README.fa.md)

A money input that **spells the amount out as you type**, in English or Persian.

```
$ 1,234.5          ▾
one thousand two hundred thirty-four dollars and fifty cents
[+10] [+50] [+100]
```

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
- Quick-add chips, required / min / max validation, bring your own live
  exchange rates, fully translatable messages.
- Pure-Dart `NumberToWords`, `Money` and `AmountFormat` you can use anywhere.

## Usage

```dart
import 'package:money_words_field/money_words_field.dart';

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

## Notes

- Words support values up to 10^18 − 1.
- English currency names follow common usage (`one Kuwaiti dinar`,
  `two reais`). Open an issue if a name should change.
- The example app bundles the Vazirmatn font (SIL OFL 1.1). Use a good
  Persian font in your own app, too.

## License

MIT.
