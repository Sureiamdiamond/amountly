# money_words_field

[English](README.md)

ورودی مبلغ که **هنگام تایپ، مبلغ رو به حروف می‌نویسه**؛ هم فارسی هم انگلیسی.

```
$ 1,234.5          ▾
one thousand two hundred thirty-four dollars and fifty cents
[+10] [+50] [+100]
```

- ۲۳ ارز آماده: دلار، یورو، پوند، درهم، لیر، دلار کانادا و استرالیا، فرانک، ین،
  یوان، روپیه، ریال سعودی و قطر، دینار کویت و عراق، روبل، افغانی، رئال، وون،
  کرون و تومان و ریال. ارز دلخواه رو هم با `Currency(...)` اضافه می‌کنی.
- مبلغ به حروف فارسی یا انگلیسی با واحد فرعی درست (سنت، پنس، فلس، کوروش...)
  و جمع و مفرد (`one penny` و `two pence`).
- انتخاب ارز داخل خود فیلد (باتم‌شیت با جستجو).
- اعشار واقعی برای هر ارز: ۲ رقم برای دلار، ۰ برای ین و تومان، ۳ برای دینار کویت.
- مبلغ به صورت عدد صحیح از **کوچک‌ترین واحد** ذخیره می‌شه، پس خطای اعشاری نداری.
- جداکننده‌ی هزارگان، ارقام فارسی اختیاری و مکان‌نمایی که کنار همون رقم می‌مونه.
- چیپ‌های افزودن سریع، اعتبارسنجی اجباری و حداقل و حداکثر، نرخ تبدیل زنده‌ی
  خودت و پیام‌های قابل ترجمه.
- توابع خالص دارت `NumberToWords` و `Money` و `AmountFormat` برای استفاده‌ی مستقل.

## استفاده

```dart
import 'package:money_words_field/money_words_field.dart';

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

## تبدیل ارز

| از ← به | نتیجه |
| --- | --- |
| تومان ⇄ ریال | دقیق (هر تومان ۱۰ ریال) |
| بقیه، با `exchangeRate` | مبلغ × نرخ |
| بقیه، بدون نرخ | **همون عدد می‌مونه** (۱۰۰ دلار ← ۱۰۰ یورو) |

`min` و `max` هم اگه به ارز دیگه‌ای باشن همین‌طور تبدیل می‌شن. اگه نرخی نباشه، اون
محدودیت برای اون ارز نادیده گرفته می‌شه.

## نکته‌ها

- حروف تا ۱۰^۱۸ − ۱ پشتیبانی می‌شه.
- جهت پیش‌فرض با `language` تعیین می‌شه: فارسی راست‌به‌چپ، انگلیسی چپ‌به‌راست.
- اپ نمونه فونت وزیرمتن (SIL OFL 1.1) رو همراه خودش داره. توی اپ خودت هم از یه فونت
  فارسی خوب استفاده کن.

## مجوز

MIT.
