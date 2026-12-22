<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/banner.png" alt="Amountly: Money, in words" width="100%">
</p>

<p align="center">
  <a href="https://pub.dev/packages/amountly"><img src="https://img.shields.io/pub/v/amountly?logo=dart&color=0175C2" alt="pub version"></a>
  <a href="https://pub.dev/packages/amountly/score"><img src="https://img.shields.io/pub/points/amountly?logo=dart&color=0175C2" alt="pub points"></a>
  <a href="https://pub.dev/packages/amountly"><img src="https://img.shields.io/pub/likes/amountly?logo=dart&color=0175C2" alt="likes"></a>
  <a href="https://github.com/Sureiamdiamond/amountly/actions/workflows/ci.yaml"><img src="https://github.com/Sureiamdiamond/amountly/actions/workflows/ci.yaml/badge.svg" alt="CI"></a>
  <a href="https://github.com/Sureiamdiamond/amountly/stargazers"><img src="https://img.shields.io/github/stars/Sureiamdiamond/amountly?style=flat&logo=github" alt="GitHub stars"></a>
  <a href="https://github.com/Sureiamdiamond/amountly/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT"></a>
  <img src="https://img.shields.io/badge/Flutter-3.19%2B-02569B?logo=flutter" alt="Flutter 3.19+">
</p>

<p align="center">
  <a href="https://sureiamdiamond.github.io/amountly/"><b>▶ دموی زنده</b></a> &nbsp;·&nbsp;
  <a href="https://pub.dev/documentation/amountly/latest/">مستندات API</a>&rlm; &nbsp;·&nbsp;
  <a href="https://github.com/Sureiamdiamond/amountly/blob/main/README.md">English</a>
</p>

---

<div dir="rtl">

پکیج **Amountly** یه ورودی مبلغ برای فلاتره که **هنگام تایپ، مبلغ رو به حروف می‌نویسه**؛ هم فارسی هم انگلیسی.
کاربر زیر عدد می‌بینه «دو میلیون و سیصد و پنجاه هزار تومان»، پس یه صفر اضافه یا
کم قبل از اینکه تبدیل به پرداخت اشتباه بشه گرفته می‌شه.

برعکسش هم کار می‌کنه: بنویس «دو میلیون و نیم» یا `1.5m`، یا «25,000,000 ریال» رو
از پیامک پیست کن تا به مبلغ تبدیل بشه. [بیشتر درباره‌ی ورودی هوشمند](#ورودی-هوشمند).

</div>

<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_fa.gif" alt="مبلغ تومان به حروف فارسی" width="330">
  &nbsp;&nbsp;
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_fa.gif" alt="نوشتن مبلغ به حروف یا پیست کردن و گرفتن عدد" width="330">
</p>

## چرا Amountly

<div dir="rtl">

<table>
  <tr>
    <td width="33%" valign="top"><b>🛡 اشتباه تایپی کمتر</b><br>مبلغ به حروف درست زیر عدده؛ همون اطمینانی که روی چک می‌گیری.</td>
    <td width="33%" valign="top"><b>🔢 بدون خطای اعشار</b><br>مبلغ به‌صورت عدد صحیح (کوچک‌ترین واحد) نگه داشته می‌شه و جمع‌ها همیشه دقیقن.</td>
    <td width="33%" valign="top"><b>🌍 فارسی‌محور</b><br>حروف و ارقام فارسی روی صفحه، ارقام لاتین برای API.</td>
  </tr>
</table>

</div>

## تصاویر

<div dir="rtl">

<table>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/persian_toman.png" width="260"><br><sub>فارسی / تومان</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/english_usd.png" width="260"><br><sub>انگلیسی / دلار</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/api_payload.png" width="260"><br><sub>ارقام فارسی، API لاتین</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/validation.png" width="260"><br><sub>اعتبارسنجی حداقل و حداکثر</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/currency_picker.png" width="260"><br><sub>انتخاب ارز با جستجو</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/pound_pence.png" width="260"><br><sub>پوند و پنس</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_words.png" width="260"><br><sub>ورودی هوشمند: با حروف بنویس</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_paste.png" width="260"><br><sub>پیست ریال، تبدیل به تومان</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_ask.png" width="260"><br><sub>دو معنی دارد؟ می‌پرسد</sub></td>
  </tr>
</table>

</div>

## ورودی هوشمند

آدم‌ها صفر نمی‌شمارن، می‌گن «دو میلیون و نیم». با `smartInput` فیلد همین رو می‌فهمه
و هنگام نوشتن نشون می‌ده متن رو چطور خونده:

```dart
MoneyWordsField(
  language: WordsLanguage.fa,
  smartInput: true,
  keyboardType: TextInputType.text, // حروف و دکمه‌ی میکروفون روی موبایل
)
```

<div dir="rtl">

| توی فیلد | نتیجه |
| --- | --- |
| دو میلیون و نیم | ۲٬۵۰۰٬۰۰۰ تومان |
| ۲٫۵ میلیون | ۲٬۵۰۰٬۰۰۰ تومان |
| صدوپنجاه‌هزار، پونصد هزار تومن | نوشتار سرهم و محاوره‌ای هم خونده می‌شه |
| ۲/۵۰۰/۰۰۰ یا ۲۵۰.۰۰۰ | با هر جداکننده‌ای که توی ایران رایجه |
| ۲۵٬۰۰۰٬۰۰۰ ریال | ۲٬۵۰۰٬۰۰۰ توی فیلد تومان، با یک خط توضیح زیرش |
| ۲٬۵۰۰٬۰۰۰ (دو میلیون و پانصد هزار) تومان | ۲٬۵۰۰٬۰۰۰ تومان، چون عدد و حروف یکی‌ان |
| `half a million` یا `1.5m` یا `1.234,56 €` | انگلیسی، شکل کوتاه و ارزهای دیگه |

</div>

وقتی از فیلد بیرون می‌ری، دکمه‌ی تأیید رو می‌زنی یا پیست می‌کنی، متن به عدد تبدیل می‌شه.

**شک داشته باشه می‌پرسه.** «دو میلیون و پانصد» روی چک یعنی ۲٬۰۰۰٬۵۰۰ ولی توی حرف زدن
یعنی ۲٬۵۰۰٬۰۰۰. فیلد هر دو رو نشون می‌ده و منتظر انتخاب می‌مونه. متنی که مبلغ نباشه هم
خطای اعتبارسنجیه و مقدار `null` می‌مونه.

این قابلیت پیش‌فرض خاموشه. اگه `keyboardType` ندی، موبایل صفحه‌کلید عددی باز می‌کنه و
ورودی هوشمند فقط به درد متن‌های پیست‌شده می‌خوره.

### گفتار، پیامک، کلیپ‌بورد

```dart
// هر متنی که داری، مثلاً خروجی یه پکیج تشخیص گفتار
controller.readText('دو میلیون و نیم');  // true و فیلد ۲٬۵۰۰٬۰۰۰ رو نشون می‌ده

// یا بدون فیلد
AmountReader.read('دو میلیون و نیم', currency: Currency.irt);
// 2,500,000 IRT
AmountReader.read('25,000,000 ریال', currency: Currency.irt);
// 2,500,000 IRT
AmountReader.read('دو میلیون و پانصد', currency: Currency.irt);
// null، چون دو معنی دارد
AmountReader.readings('دو میلیون و پانصد', fallback: Currency.irt);
// [2,500,000 IRT, 2,000,500 IRT]
```

### پیشنهاد مبلغ هنگام تایپ

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/suggest_fa.gif" alt="نوشتن ۱۵ و انتخاب ۱٫۵ میلیون" width="330"></p>

```dart
MoneyWordsField(
  showSuggestions: true,
  quickAmounts: const [100000, 500000, 1000000], // مبلغ‌های معمول اپ خودت
)
```

پیشنهادها `min` و `max` رو رعایت می‌کنن. برای فیلد خودت هم `AmountSuggestions.of(money)` هست.

## ویژگی‌ها

- ۲۳ ارز آماده: دلار، یورو، پوند، درهم، لیر، دلار کانادا و استرالیا، فرانک، ین،
  یوان، روپیه، ریال سعودی و قطر، دینار کویت و عراق، روبل، افغانی، رئال، وون،
  کرون و تومان و ریال. ارز دلخواه رو هم با `Currency(...)` اضافه می‌کنی.
- **ورودی هوشمند**: «دو میلیون و نیم»، `1.5m` یا متن پیست‌شده به مبلغ تبدیل می‌شه و
  اگه دو معنی داشته باشه می‌پرسه.
- **پیشنهاد هنگام تایپ**: با نوشتن ۱۵، مبلغ‌های ۱۵ هزار، ۱۵۰ هزار و ۱٫۵ میلیون.
- مبلغ به حروف فارسی یا انگلیسی با واحد فرعی درست (سنت، پنس، فلس، کوروش...)
  و جمع و مفرد (`one penny` و `two pence`).
- انتخاب ارز داخل خود فیلد (باتم‌شیت با جستجو).
- اعشار واقعی برای هر ارز: ۲ رقم برای دلار، ۰ برای ین و تومان، ۳ برای دینار کویت.
- مبلغ به صورت عدد صحیح از **کوچک‌ترین واحد** ذخیره می‌شه، پس خطای اعشاری نداری.
- جداکننده‌ی هزارگان، ارقام فارسی اختیاری و مکان‌نمایی که کنار همون رقم می‌مونه.
- **رقم فارسی تو UI، رقم انگلیسی برای API**: `controller.apiValue` و
  `Money.toApiString()` و فرمتر ارقام برای هر فیلد متنی.
- چیپ‌های افزودن سریع، اعتبارسنجی اجباری و حداقل و حداکثر، نرخ تبدیل زنده‌ی
  خودت و پیام‌های قابل ترجمه.
- توابع خالص دارت `NumberToWords` و `Money` و `AmountFormat` برای استفاده‌ی مستقل.

## مثال‌ها

هر قابلیت با گیف و کدش. در [دموی زنده](https://sureiamdiamond.github.io/amountly/) همه را یک‌جا امتحان کن.

### ۱. تایپ کن، به حروف ببین

مبلغ هنگام تایپ زیر عدد به حروف نوشته می‌شود.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_en.gif" alt="۱. تایپ کن، به حروف ببین" width="330"></p>

```dart
MoneyWordsField(
  language: WordsLanguage.en,
  onChanged: (money) => print(money),
)
```

### ۲. حروف فارسی و تومان

حروف و ارقام فارسی، راست‌به‌چپ، با تومان و ریال.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_fa.gif" alt="۲. حروف فارسی و تومان" width="330"></p>

```dart
MoneyWordsField(
  language: WordsLanguage.fa,
  initialCurrency: Currency.irt,
)
```

### ۳. تغییر ارز

مبلغ با نرخ‌های خودت تبدیل می‌شود.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/currency.gif" alt="۳. تغییر ارز" width="330"></p>

```dart
final controller = MoneyFieldController(
  exchangeRate: (from, to) => myRates.lookup(from.code, to.code),
);
MoneyWordsField(controller: controller)
```

### ۴. اعتبارسنجی

اجباری، حداقل، حداکثر و قانون‌های خودت.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/validation.gif" alt="۴. اعتبارسنجی" width="330"></p>

```dart
MoneyWordsField(
  isRequired: true,
  min: Currency.usd.of(10),
  max: Currency.usd.of(5000),
  validator: MoneyValidators.multipleOf(500, 'مضرب ۵ دلار'),
)
```

### ۵. فارسی روی صفحه، لاتین برای API

کنترلر همیشه مقدار لاتین تمیز می‌دهد.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/api.gif" alt="۵. فارسی روی صفحه، لاتین برای API" width="330"></p>

```dart
controller.apiValue; // "1250000"
controller.toJson();
```

### ۶. مبلغ‌های خیلی بزرگ

پیش‌فرض `maxDigits` برابر ۱۲ است و تا ۳۶ می‌رود؛ داخل پکیج `BigInt` است.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/large.gif" alt="۶. مبلغ‌های خیلی بزرگ" width="330"></p>

```dart
MoneyWordsField(maxDigits: 20)
controller.minorBig; // BigInt, exact on web and mobile
```

### ۷. ارقام فارسی هنگام تایپ

ارقام لاتین روی هر کیبورد به ارقام فارسی تبدیل می‌شوند.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/digits.gif" alt="۷. ارقام فارسی هنگام تایپ" width="330"></p>

```dart
MoneyWordsField(language: WordsLanguage.fa)
// or on any TextField:
TextField(inputFormatters: const [PersianDigitsInputFormatter()])
```

## نصب

```yaml
dependencies:
  amountly: ^1.6.0
```

## استفاده

```dart
import 'package:amountly/amountly.dart';

MoneyWordsField(
  initialCurrency: Currency.irt,
  currencies: [Currency.irt, Currency.usd, Currency.eur, Currency.aed],
  language: WordsLanguage.fa,
  isRequired: true,
  min: const Money(10000, Currency.irt),
  onChanged: (Money? money) => print(money),
)
```

با کنترلر:

```dart
final controller = MoneyFieldController(currency: Currency.irt);

MoneyWordsField(controller: controller, language: WordsLanguage.fa);

controller.money;                    // Money یا null
controller.currency = Currency.irr;  // تبدیل دقیق تومان به ریال
```

مبلغ به حروف بدون ویجت:

```dart
const m = Money(12345, Currency.usd);
m.toWords(language: WordsLanguage.fa); // صد و بیست و سه دلار و چهل و پنج سنت
m.toWords(language: WordsLanguage.en); // one hundred twenty-three dollars and forty-five cents
```

## ارقام فارسی در UI، ارقام انگلیسی برای API

بیشتر بک‌اندها `۱٬۲۵۰٬۰۰۰` رو نمی‌فهمن. فیلد می‌تونه ارقام و جداکننده‌ی فارسی رو
نشون بده و تو متن تمیز انگلیسی بفرستی:

```dart
final controller = MoneyFieldController(currency: Currency.irt);

MoneyWordsField(controller: controller, language: WordsLanguage.fa);
// کاربر می‌بینه: ۱,۲۵۰,۰۰۰   تومان

controller.apiValue;   // "1250000"   رقم انگلیسی، بدون جداکننده
controller.toJson();   // {amount: 1250000, minor: 1250000, currency: IRT, decimals: 0}
controller.minor;      // 1250000     عدد صحیح، امن‌ترین چیز برای ارسال
```

کلاس `Money` هم همین توابع رو داره و `Money.tryParse` هر نوع رقمی رو می‌خونه:

```dart
Money(123450, Currency.usd).toApiString();   // "1234.50"
Money.tryParse('۱٬۲۳۴٫۵', Currency.usd);      // 1234.50 USD
```

برای فیلدهای متنی معمولی (موبایل، کد ملی، کد تأیید) و هر رشته:

```dart
TextField(
  controller: phone,
  inputFormatters: const [PersianDigitsInputFormatter()], // نمایش ۰۹۱۲...
);
phone.latinText;               // "0912..." برای API

LatinDigitsInputFormatter();   // یا همون موقع تایپ انگلیسی کن
'۱۲۳'.latinDigits;             // "123"
'123'.persianDigits;           // "۱۲۳"
Digits.toLatin('۱٬۲۵۰٫۵۰');     // "1,250.50"
```

## تبدیل ارز

<div dir="rtl">

| از ← به | نتیجه |
| --- | --- |
| تومان ⇄ ریال | دقیق (هر تومان ۱۰ ریال) |
| بقیه، با `exchangeRate` | مبلغ × نرخ |
| بقیه، بدون نرخ | **همون عدد می‌مونه** (۱۰۰ دلار ← ۱۰۰ یورو) |

</div>

محدودیت‌های `min` و `max` هم اگه به ارز دیگه‌ای باشن همین‌طور تبدیل می‌شن. اگه نرخی نباشه، اون
محدودیت برای اون ارز نادیده گرفته می‌شه.

## بدون ویجت هم کار می‌کند

کلاس `Money` برای رسید، PDF و پیامک هم کاربرد دارد و حساب‌وکتاب را امن و روی کوچک‌ترین
واحد (بدون اعشار شناور) انجام می‌دهد:

```dart
final total = Money(1050, Currency.usd) + Money(250, Currency.usd);
total.toWords(language: WordsLanguage.en);
// thirteen dollars

Money(2500000, Currency.irt).toWords();
// دو میلیون و پانصد هزار تومان
```

مقایسه (`<`، `>=`، `compareTo`) و `+`، `-`، `* int` فقط بین یک ارز مجازند؛
برای ارزهای مختلف اول `convertTo` را بزنید، وگرنه خطا می‌دهد.

### حروف زیر فیلد خودت

اگر از قبل یک `TextField` داری (با دکوریشن و ولیدیشن و اتصال فرم خودت)، همان را نگه دار و فقط خط حروف را زیرش بگذار:

```dart
final controller = TextEditingController();

Column(children: [
  TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    // ارقام فارسی و عربی هنگام تایپ لاتین می‌شوند، بدون عوض کردن کیبورد.
    inputFormatters: const [LatinDigitsInputFormatter()],
  ),
  AmountWordsText(
    controller: controller,
    currency: Currency.irt,
    language: WordsLanguage.fa,
  ),
]);
```

بدون ویجت هم می‌شود: `AmountWords.fromText('۱۲۳٬۰۰۰', currency: Currency.irt)` متن حروف را برمی‌گرداند (و اگر رقمی نبود `null`).

### فیلد ریال، حروف تومان

اپ‌های بانکی معمولاً ریال می‌گیرند ولی مبلغ را تومان می‌خوانند. فیلد را با یک
ارز نگه دار و حروف را با ارز دیگر بنویس:

```dart
AmountWordsText(
  controller: controller,
  currency: Currency.irr,        // چیزی که فیلد نگه می‌دارد
  wordsCurrency: Currency.irt,   // چیزی که حروف می‌گویند
  nullIfZero: true,              // به جای «صفر تومان» چیزی نشان نده
)

AmountWords.fromText(text, currency: Currency.irr, wordsCurrency: Currency.irt);
```

پیش‌فرض فارسی ۱٬۰۰۰ را «هزار» می‌نویسد؛ با `omitOneBeforeThousand: false`
می‌شود «یک هزار». برای مقایسه فیلد با مقدار ذخیره‌شده بدون توجه به رقم و
جداکننده از `AmountFormat.valuesEqual(a, b)` استفاده کن.
`LatinDigitsInputFormatter` تا `separators: true` ندهی `.` و `,` را دست نمی‌زند.

### پیشوند و عدد فشرده

```dart
AmountWordsText(controller: c, currency: Currency.irt, prefix: 'معادل: ');

AmountFormat.abbreviate(1500000);                  // ۱٫۵ میلیون
AmountFormat.abbreviate(1500000, persian: false);  // 1.5M
```

### سبک چک، MoneyText و چیپ مقیاس

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/cheque.gif" width="320" alt="سبک چک، چیپ مقیاس و MoneyText"></p>

```dart
// حروف مثل چک بانکی بسته می‌شود: «فقط صد هزار تومان»
MoneyWordsField(chequeStyle: true, showScale: true);   // + چیپ «۱٫۵ میلیون»

// نمای فقط‌خواندنی برای لیست و رسید
MoneyText(
  const Money(1500000, Currency.irt),
  showWords: true,
  chequeStyle: true,
);
```

### ولیدیتورها

```dart
MoneyWordsField(
  initialCurrency: Currency.irt,
  validator: MoneyValidators.all([
    MoneyValidators.required('مبلغ را وارد کنید'),
    MoneyValidators.multipleOf(1000, 'مبلغ باید مضربی از ۱٬۰۰۰ باشد'),
    MoneyValidators.range(
      Money(10000, Currency.irt),
      Money(5000000, Currency.irt),
      'بین ۱۰٬۰۰۰ تا ۵٬۰۰۰٬۰۰۰ تومان',
    ),
  ]),
)
```

## مبلغ‌های خیلی بزرگ

مبلغ داخل پکیج با `BigInt` نگه داشته می‌شه، پس حتی بیشتر از ۲^۵۳ − ۱ هم هیچ رقمی از دست نمی‌ره
(روی وب `int` دارت یه عدد جاوااسکریپته و فقط تا همین حد دقیقه؛ روی اندروید و iOS ۶۴ بیتیه).
پیش‌فرض `maxDigits` همون ۱۲ رقمه و خودت تا ۳۶ رقم بالاش ببر:

```dart
MoneyWordsField(maxDigits: 20, controller: controller);

controller.minorBig;   // BigInt، همیشه دقیق
controller.minor;      // int؛ بالای ۲^۵۳ − ۱ خطا می‌ده
Money.fromBigInt(BigInt.parse('1234567890123456789012'), Currency.usd);
```

## نکته‌ها

- حروف تا ۳۶ رقم (دسیلیون) پشتیبانی می‌شه.
- جهت پیش‌فرض با `language` تعیین می‌شه: فارسی راست‌به‌چپ، انگلیسی چپ‌به‌راست.
- اپ نمونه فونت وزیرمتن (SIL OFL 1.1) رو همراه خودش داره. توی اپ خودت هم از یه فونت
  فارسی خوب استفاده کن.

## مشارکت

- **مبلغی رو اشتباه خوند یا نوشت؟**
  [متن و جواب درستش رو بفرست](https://github.com/Sureiamdiamond/amountly/issues/new?template=wrong_amount.yml)، فارسی هم می‌شه.
- **باگ دیدی یا ایده‌ای داری؟** [یه issue باز کن](https://github.com/Sureiamdiamond/amountly/issues/new/choose).
- **می‌خوای کد بزنی؟** [راهنمای مشارکت](https://github.com/Sureiamdiamond/amountly/blob/main/.github/CONTRIBUTING.md)
  نشون می‌ده تست‌ها چطور اجرا می‌شن و ارز یا کلمه‌ی جدید رو کجا اضافه کنی.

اگه Amountly به کارت اومد، یه ⭐ روی [گیت‌هاب](https://github.com/Sureiamdiamond/amountly) یا 👍 روی
[pub.dev](https://pub.dev/packages/amountly) کمک می‌کنه بقیه هم پیداش کنن.

## مجوز

مجوز MIT © سید پارسا بنی‌طبا
