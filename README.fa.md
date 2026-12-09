<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/icon/icon-512.png" alt="Amountly" width="120">
</p>

<h1 align="center">Amountly</h1>
<p align="center"><i>ورودی مبلغ که مبلغ رو به حروف می‌نویسه.</i></p>

[English](README.md)

<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_fa.gif" alt="مبلغ تومان به حروف فارسی" width="330">
  &nbsp;&nbsp;
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_en.gif" alt="English amount in words" width="330">
</p>

<p align="center">
  <a href="https://sureiamdiamond.github.io/amountly/"><b>▶ دموی زنده (توی مرورگر اجرا می‌شه)</b></a>
</p>

ورودی مبلغ که **هنگام تایپ، مبلغ رو به حروف می‌نویسه**؛ هم فارسی هم انگلیسی.
کاربر زیر عدد می‌بینه «دو میلیون و سیصد و پنجاه هزار تومان»، پس یه صفر اضافه یا
کم قبل از اینکه تبدیل به پرداخت اشتباه بشه گرفته می‌شه.

## تصاویر

<table>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/persian_toman.png" width="260"><br><sub>فارسی / تومان</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/english_usd.png" width="260"><br><sub>انگلیسی / دلار</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/validation.png" width="260"><br><sub>اعتبارسنجی حداقل و حداکثر</sub></td>
    <td align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/currency_picker.png" width="260"><br><sub>انتخاب ارز با جستجو</sub></td>
  </tr>
</table>

## ویژگی‌ها

- ۲۳ ارز آماده: دلار، یورو، پوند، درهم، لیر، دلار کانادا و استرالیا، فرانک، ین،
  یوان، روپیه، ریال سعودی و قطر، دینار کویت و عراق، روبل، افغانی، رئال، وون،
  کرون و تومان و ریال. ارز دلخواه رو هم با `Currency(...)` اضافه می‌کنی.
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

## نصب

```yaml
dependencies:
  amountly: ^1.0.0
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

`Money` هم همین توابع رو داره و `Money.tryParse` هر نوع رقمی رو می‌خونه:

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

| از ← به | نتیجه |
| --- | --- |
| تومان ⇄ ریال | دقیق (هر تومان ۱۰ ریال) |
| بقیه، با `exchangeRate` | مبلغ × نرخ |
| بقیه، بدون نرخ | **همون عدد می‌مونه** (۱۰۰ دلار ← ۱۰۰ یورو) |

`min` و `max` هم اگه به ارز دیگه‌ای باشن همین‌طور تبدیل می‌شن. اگه نرخی نباشه، اون
محدودیت برای اون ارز نادیده گرفته می‌شه.

## بدون ویجت هم کار می‌کند

`Money` برای رسید، PDF و پیامک هم کاربرد دارد و حساب‌وکتاب را امن و روی کوچک‌ترین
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

## نکته‌ها

- حروف تا ۲^۵۳ − ۱ (۹٬۰۰۷٬۱۹۹٬۲۵۴٬۷۴۰٬۹۹۱) پشتیبانی می‌شه؛ بزرگ‌ترین عدد صحیحی که روی همهٔ پلتفرم‌ها از جمله وب دقیقه.
- جهت پیش‌فرض با `language` تعیین می‌شه: فارسی راست‌به‌چپ، انگلیسی چپ‌به‌راست.
- اپ نمونه فونت وزیرمتن (SIL OFL 1.1) رو همراه خودش داره. توی اپ خودت هم از یه فونت
  فارسی خوب استفاده کن.

## مجوز

MIT.
