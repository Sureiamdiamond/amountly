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
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_fa.gif" alt="نوشتن ۱۴٬۵۰۰٬۰۰۰ و دیدن آن به حروف" width="370">
  &nbsp;
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_fa.gif" alt="نوشتن مبلغ به حروف، به شکل کوتاه یا پیست کردن و گرفتن عدد" width="370">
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

## ویژگی‌ها

همه‌ی قابلیت‌ها با گیف، ضبط‌شده از خود ویجت. روی هر کدوم بزن تا کدش رو ببینی.
بیشترشون رو توی [دموی زنده](https://sureiamdiamond.github.io/amountly/) هم می‌تونی امتحان کنی.

<div dir="rtl">

<table>
  <tr>
    <td align="center" valign="top" width="33%"><a href="#مبلغ-به-حروف-هنگام-تایپ"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_fa.gif" alt="مبلغ به حروف" width="260"></a><br><b><a href="#مبلغ-به-حروف-هنگام-تایپ">مبلغ به حروف</a></b><br><sub>فارسی یا انگلیسی، با سنت و پنس</sub></td>
    <td align="center" valign="top" width="33%"><a href="#ورودی-هوشمند"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_fa.gif" alt="ورودی هوشمند" width="260"></a><br><b><a href="#ورودی-هوشمند">ورودی هوشمند</a></b><br><sub>حروف، شکل کوتاه، پیست؛ شک کنه می‌پرسه</sub></td>
    <td align="center" valign="top" width="33%"><a href="#پیشنهاد-مبلغ-هنگام-تایپ"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/suggest_fa.gif" alt="پیشنهاد هنگام تایپ" width="260"></a><br><b><a href="#پیشنهاد-مبلغ-هنگام-تایپ">پیشنهاد هنگام تایپ</a></b><br><sub>از ۱۵ به ۱۵۰ هزار و ۱٫۵ میلیون</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><a href="#گفتار-پیامک-کلیپ‌بورد"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/message_fa.gif" alt="گفتار و پیامک" width="260"></a><br><b><a href="#گفتار-پیامک-کلیپ‌بورد">گفتار و پیامک</a></b><br><sub>متن گفته‌شده یا کپی‌شده می‌شه مبلغ</sub></td>
    <td align="center" valign="top" width="33%"><a href="#۲۳-ارز-با-جستجو"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/picker_fa.gif" alt="۲۳ ارز" width="260"></a><br><b><a href="#۲۳-ارز-با-جستجو">۲۳ ارز</a></b><br><sub>انتخاب از لیست با جستجو</sub></td>
    <td align="center" valign="top" width="33%"><a href="#تغییر-و-تبدیل-ارز"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/currency_fa.gif" alt="تغییر و تبدیل ارز" width="260"></a><br><b><a href="#تغییر-و-تبدیل-ارز">تغییر و تبدیل ارز</a></b><br><sub>تومان و ریال دقیق، بقیه با نرخ خودت</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><a href="#مبلغ‌های-سریع"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/chips_fa.gif" alt="مبلغ‌های سریع" width="260"></a><br><b><a href="#مبلغ‌های-سریع">مبلغ‌های سریع</a></b><br><sub>هر ضربه به مبلغ اضافه می‌کنه</sub></td>
    <td align="center" valign="top" width="33%"><a href="#اعتبارسنجی"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/validation_fa.gif" alt="اعتبارسنجی" width="260"></a><br><b><a href="#اعتبارسنجی">اعتبارسنجی</a></b><br><sub>اجباری، حداقل، حداکثر، قانون خودت</sub></td>
    <td align="center" valign="top" width="33%"><a href="#ارقام-فارسی-در-ui-ارقام-انگلیسی-برای-api"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/api_fa.gif" alt="ارقام انگلیسی برای API" width="260"></a><br><b><a href="#ارقام-فارسی-در-ui-ارقام-انگلیسی-برای-api">ارقام انگلیسی برای API</a></b><br><sub>روی صفحه هر چی که باشه</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><a href="#ارقام-فارسی-هنگام-تایپ"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/digits_fa.gif" alt="ارقام فارسی هنگام تایپ" width="260"></a><br><b><a href="#ارقام-فارسی-هنگام-تایپ">ارقام فارسی هنگام تایپ</a></b><br><sub>با هر کیبورد، توی هر فیلد</sub></td>
    <td align="center" valign="top" width="33%"><a href="#ویرایش-وسط-عدد"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/edit_fa.gif" alt="ویرایش وسط عدد" width="260"></a><br><b><a href="#ویرایش-وسط-عدد">ویرایش وسط عدد</a></b><br><sub>مکان‌نما سر جاش می‌مونه</sub></td>
    <td align="center" valign="top" width="33%"><a href="#مبلغ‌های-خیلی-بزرگ"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/large_fa.gif" alt="مبلغ‌های خیلی بزرگ" width="260"></a><br><b><a href="#مبلغ‌های-خیلی-بزرگ">مبلغ‌های خیلی بزرگ</a></b><br><sub>تا ۳۶ رقم، روی وب هم دقیق</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><a href="#حروف-زیر-فیلد-خودت"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/own_field_fa.gif" alt="حروف زیر فیلد خودت" width="260"></a><br><b><a href="#حروف-زیر-فیلد-خودت">حروف زیر فیلد خودت</a></b><br><sub>فیلد خودت بمونه، یه ویجت اضافه کن</sub></td>
    <td align="center" valign="top" width="33%"><a href="#فیلد-ریال-حروف-تومان"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/rial_fa.gif" alt="فیلد ریال، حروف تومان" width="260"></a><br><b><a href="#فیلد-ریال-حروف-تومان">فیلد ریال، حروف تومان</a></b><br><sub>یه ارز تایپ می‌شه، یکی خونده می‌شه</sub></td>
    <td align="center" valign="top" width="33%"><a href="#پیشوند-و-عدد-فشرده"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/short_fa.gif" alt="پیشوند و عدد فشرده" width="260"></a><br><b><a href="#پیشوند-و-عدد-فشرده">پیشوند و عدد فشرده</a></b><br><sub>۱٫۵ میلیون، با کلمه‌ی خودت جلوش</sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><a href="#سبک-چک-moneytext-و-چیپ-مقیاس"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/cheque_fa.gif" alt="سبک چک" width="260"></a><br><b><a href="#سبک-چک-moneytext-و-چیپ-مقیاس">سبک چک</a></b><br><sub>حروف با «فقط» و نمای رسید</sub></td>
    <td align="center" valign="top" width="33%"><a href="#پوند-و-پنس"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/pence_fa.gif" alt="پوند و پنس" width="260"></a><br><b><a href="#پوند-و-پنس">پوند و پنس</a></b><br><sub>واحد فرعی درست برای هر ارز</sub></td>
    <td align="center" valign="top" width="33%"><a href="#واحد-خودت"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/unit_fa.gif" alt="واحد خودت" width="260"></a><br><b><a href="#واحد-خودت">واحد خودت</a></b><br><sub>طلای گرمی، امتیاز، توکن</sub></td>
  </tr>
</table>

</div>

این‌ها هم هست:

- **اعشار واقعی هر ارز**: ۲ رقم برای دلار، ۰ برای ین و تومان، ۳ برای دینار کویت.
- **بدون خطای اعشاری**: مبلغ به صورت عدد صحیح از **کوچک‌ترین واحد** ذخیره می‌شه.
- **هر کیبوردی**: ارقام لاتین، فارسی و عربی همه خونده می‌شن.
- **متن‌های خودت**: همه‌ی برچسب‌ها و پیام‌های خطا قابل ترجمه‌ان.
- **هسته‌ی خالص دارت**: `NumberToWords` و `Money` و `AmountFormat` بدون ویجت هم کار می‌کنن.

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

## نوشتن مبلغ

### مبلغ به حروف هنگام تایپ

مبلغ زیر عدد به حروف نوشته می‌شه، فارسی یا انگلیسی، با واحد فرعی درست (سنت، پنس، فلس، کوروش...)
و جمع و مفرد (`one penny` و `two pence`).

<p align="center">
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_fa.gif" alt="مبلغ تومان به حروف فارسی" width="360">
  &nbsp;
  <img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/typing_en.gif" alt="مبلغ دلار به حروف انگلیسی" width="360">
</p>

```dart
// حروف و ارقام فارسی، راست‌به‌چپ، به تومان
MoneyWordsField(
  language: WordsLanguage.fa,
  initialCurrency: Currency.irt,
)

MoneyWordsField(
  language: WordsLanguage.en,
  onChanged: (money) => print(money),
)
```

اگه `language` ندی، زبان خود اپ رو برمی‌داره.

### ورودی هوشمند

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/smart_fa.gif" alt="نوشتن مبلغ به حروف، به شکل کوتاه، پیست کردن و انتخاب بین دو معنی" width="360"></p>

آدم‌ها صفر نمی‌شمارن، می‌گن «دو میلیون و نیم». با `smartInput` فیلد همین رو می‌فهمه
و هنگام نوشتن نشون می‌ده متن رو چطور خونده:

```dart
MoneyWordsField(
  language: WordsLanguage.fa,
  initialCurrency: Currency.irt, // تومان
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

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/message_fa.gif" alt="یک مبلغ از گفتار و یکی از پیامک" width="360"></p>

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

متن باید خود مبلغ باشه، حداکثر با کلمه‌ای مثل «مبلغ:» کنارش. توی یه پیامک کامل دنبال مبلغ
نمی‌گرده؛ همون تکه‌ای رو بهش بده که مبلغ داخلشه.

### پیشنهاد مبلغ هنگام تایپ

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/suggest_fa.gif" alt="نوشتن ۱۵ و انتخاب ۱٫۵ میلیون" width="360"></p>

```dart
MoneyWordsField(
  showSuggestions: true,
  quickAmounts: const [100000, 500000, 1000000], // مبلغ‌های معمول اپ خودت
)
```

پیشنهادها `min` و `max` رو رعایت می‌کنن. برای فیلد خودت هم `AmountSuggestions.of(money)` هست.

### مبلغ‌های سریع

دکمه‌هایی که به مبلغ اضافه می‌کنن. هر ارز مبلغ‌های خودش رو داره.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/chips_fa.gif" alt="زدن دکمه‌های ۱ میلیون، ۵۰۰ هزار و ۱۰۰ هزار" width="360"></p>

```dart
MoneyWordsField(
  initialCurrency: Currency.irt,
  quickAmounts: const [100000, 500000, 1000000], // با [] پنهان می‌شن
)
```

### ارقام فارسی هنگام تایپ

ارقام لاتین روی هر کیبورد به ارقام فارسی تبدیل می‌شن.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/digits_fa.gif" alt="کلیدهای لاتین که فارسی دیده می‌شوند" width="360"></p>

```dart
MoneyWordsField(language: WordsLanguage.fa)
// یا روی هر فیلد متنی:
TextField(inputFormatters: const [PersianDigitsInputFormatter()])
```

### ویرایش وسط عدد

جداکننده‌ها هنگام تایپ جابه‌جا می‌شن و مکان‌نما کنار همون رقم می‌مونه. همین فرمتر روی
فیلد خودت هم کار می‌کنه.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/edit_fa.gif" alt="نوشتن و پاک کردن وسط ۱٬۲۵۰٬۰۰۰" width="360"></p>

```dart
TextField(
  inputFormatters: const [AmountInputFormatter(persianDigits: true)],
)
```

### مبلغ‌های خیلی بزرگ

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/large_fa.gif" alt="نوشتن یک عدد بیست رقمی و خواندنش به حروف" width="360"></p>

مبلغ داخل پکیج با `BigInt` نگه داشته می‌شه، پس حتی بیشتر از ۲^۵۳ − ۱ هم هیچ رقمی از دست نمی‌ره
(روی وب `int` دارت یه عدد جاوااسکریپته و فقط تا همین حد دقیقه؛ روی اندروید و iOS ۶۴ بیتیه).
پیش‌فرض `maxDigits` همون ۱۲ رقمه و خودت تا ۳۶ رقم بالاش ببر:

```dart
MoneyWordsField(maxDigits: 20, controller: controller);

controller.minorBig;   // BigInt، همیشه دقیق
controller.minor;      // int؛ بالای ۲^۵۳ − ۱ خطا می‌ده
Money.fromBigInt(BigInt.parse('1234567890123456789012'), Currency.usd);
```

## اعتبارسنجی

اجباری، حداقل، حداکثر و قانون‌های خودت، با پیام‌های قابل ترجمه.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/validation_fa.gif" alt="مبلغ کمتر از حداقل، بیشتر از حداکثر و مبلغ درست" width="360"></p>

```dart
MoneyWordsField(
  initialCurrency: Currency.irt,
  isRequired: true,
  min: Currency.irt.of(10000),
  max: Currency.irt.of(5000000),
  validator: MoneyValidators.multipleOf(1000, 'مضرب ۱٬۰۰۰ تومان'),
)
```

کلاس `MoneyValidators` قانون‌های معمول رو داره و با `all` کنار هم می‌ذاریشون:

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

## ارزها

### ۲۳ ارز با جستجو

دلار، یورو، پوند، درهم، لیر، دلار کانادا و استرالیا، فرانک، ین، یوان، روپیه‌ی هند و پاکستان،
ریال سعودی و قطر، دینار کویت و عراق، روبل، افغانی، رئال، وون، کرون، و تومان و ریال.
لیست ارزها باتم‌شیتی با جستجوئه که داخل خود فیلده.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/picker_fa.gif" alt="باز کردن لیست ارزها، جستجوی یورو و انتخابش" width="360"></p>

```dart
MoneyWordsField(
  currencies: const [Currency.irt, Currency.usd, Currency.eur], // پیش‌فرض: همه
)
```

### تغییر و تبدیل ارز

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/currency_fa.gif" alt="تبدیل ۱٬۵۰۰٬۰۰۰ تومان به ریال و برعکس" width="360"></p>

<div dir="rtl">

| از ← به | نتیجه |
| --- | --- |
| تومان ⇄ ریال | دقیق (هر تومان ۱۰ ریال) |
| بقیه، با `exchangeRate` | مبلغ × نرخ |
| بقیه، بدون نرخ | **همون عدد می‌مونه** (۱۰۰ دلار ← ۱۰۰ یورو) |

</div>

محدودیت‌های `min` و `max` هم اگه به ارز دیگه‌ای باشن همین‌طور تبدیل می‌شن. اگه نرخی نباشه، اون
محدودیت برای اون ارز نادیده گرفته می‌شه.

```dart
MoneyWordsField(
  exchangeRate: (from, to) => myRates.lookup(from.code, to.code), // double?
)
```

### پوند و پنس

هر ارز واحد فرعی خودش رو داره. توی انگلیسی، `britishAnd` همون «and» انگلیسی بریتانیایی رو اضافه می‌کنه.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/pence_fa.gif" alt="یک پوند، یک پوند و یک پنس، صد و دو پوند و دو پنس" width="360"></p>

```dart
MoneyWordsField(initialCurrency: Currency.gbp, britishAnd: true)
// 102.02: one hundred and two pounds and two pence
```

### واحد خودت

طلا، امتیاز، توکن: هر چیزی که اسم داشته باشه، تا ۴ رقم اعشار.

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/unit_fa.gif" alt="دو و نیم گرم طلا و بعد ده گرم بیشتر" width="360"></p>

```dart
const gold = Currency(
  code: 'GOLD',
  symbol: 'g',
  nameEn: 'Gold',
  nameFa: 'طلا',
  unitEn: 'gram of gold',
  unitPluralEn: 'grams of gold',
  unitFa: 'گرم طلا',
  decimals: 3,
  minorEn: 'milligram',
  minorPluralEn: 'milligrams',
  minorFa: 'میلی‌گرم',
  quickAmounts: [1, 5, 10],
);

MoneyWordsField(initialCurrency: gold, currencies: const [gold])
```

## ارقام فارسی در UI، ارقام انگلیسی برای API

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/api_fa.gif" alt="ارقام فارسی توی فیلد و لاتین توی درخواست" width="360"></p>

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

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/own_field_fa.gif" alt="یک فیلد با ظاهر خودش و حروف زیر آن" width="360"></p>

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

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/rial_fa.gif" alt="۲۵٬۰۰۰٬۰۰۰ ریال توی فیلد و دو میلیون و پانصد هزار تومان به حروف" width="360"></p>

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

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/short_fa.gif" alt="۱٬۵۰۰٬۰۰۰ به شکل ۱٫۵ میلیون با پیشوند معادل" width="360"></p>

```dart
AmountWordsText(controller: c, currency: Currency.irt, prefix: 'معادل: ');

AmountFormat.abbreviate(1500000);                  // ۱٫۵ میلیون
AmountFormat.abbreviate(1500000, persian: false);  // 1.5M
```

### سبک چک، MoneyText و چیپ مقیاس

<p align="center"><img src="https://raw.githubusercontent.com/Sureiamdiamond/amountly/main/doc/screenshots/cheque_fa.gif" alt="حروف با فقط، چیپ ۱۵ میلیون و MoneyText" width="360"></p>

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
