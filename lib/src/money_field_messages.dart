/// The texts used by [MoneyWordsField] for validation and the currency picker.
///
/// Use [MoneyFieldMessages.fa] or [MoneyFieldMessages.en], or build your own to
/// translate into another language.
class MoneyFieldMessages {
  /// Creates a custom set of messages.
  const MoneyFieldMessages({
    required this.label,
    required this.empty,
    required this.min,
    required this.max,
    required this.pickCurrency,
    required this.searchCurrency,
    required this.changeCurrency,
    this.unreadable = "Couldn't read this amount",
    this.whichOne = 'Which amount did you mean?',
  });

  /// The floating label of the field.
  final String label;

  /// Shown when the field is required and empty.
  final String empty;

  /// Builds the "too small" message from the formatted minimum.
  final String Function(String formattedMin) min;

  /// Builds the "too large" message from the formatted maximum.
  final String Function(String formattedMax) max;

  /// Title of the currency picker.
  final String pickCurrency;

  /// Hint of the currency search box.
  final String searchCurrency;

  /// Accessibility label of the currency button. Receives nothing; the current
  /// currency is appended by the widget.
  final String changeCurrency;

  /// Smart input: shown when the text in the field is not an amount.
  final String unreadable;

  /// Smart input: shown when the text can mean several amounts, above the
  /// amounts to choose from.
  final String whichOne;

  /// Persian messages.
  static const MoneyFieldMessages fa = MoneyFieldMessages(
    label: 'مبلغ',
    empty: 'لطفاً مبلغ را وارد کنید',
    min: _faMin,
    max: _faMax,
    pickCurrency: 'انتخاب واحد پول',
    searchCurrency: 'جستجوی ارز',
    changeCurrency: 'تغییر واحد پول. واحد فعلی',
    unreadable: 'این مبلغ خوانده نشد. مثلاً بنویسید ۲٫۵ میلیون',
    whichOne: 'کدام مبلغ منظورتان است؟',
  );

  /// English messages.
  static const MoneyFieldMessages en = MoneyFieldMessages(
    label: 'Amount',
    empty: 'Please enter an amount',
    min: _enMin,
    max: _enMax,
    pickCurrency: 'Select currency',
    searchCurrency: 'Search currency',
    changeCurrency: 'Change currency. Current currency',
    unreadable: "Couldn't read this amount. Try 2.5 million",
  );

  static String _faMin(String a) => 'حداقل مبلغ مجاز $a است';
  static String _faMax(String a) => 'حداکثر مبلغ مجاز $a است';
  static String _enMin(String a) => 'The minimum amount is $a';
  static String _enMax(String a) => 'The maximum amount is $a';
}
