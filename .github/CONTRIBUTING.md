# Contributing to Amountly

Bug reports, wrong words and pull requests are all welcome, in English or
Persian.

## Report something

- **An amount is read or spelled wrong:**
  [send the text and what it should be](https://github.com/Sureiamdiamond/amountly/issues/new?template=wrong_amount.yml).
- **Something else is broken:**
  [report a bug](https://github.com/Sureiamdiamond/amountly/issues/new?template=bug_report.yml).
- **Something is missing:**
  [request a feature](https://github.com/Sureiamdiamond/amountly/issues/new?template=feature_request.yml).
  Please do this before you write the code for a big change.

## Set up

You need Flutter 3.19 or newer.

```bash
git clone https://github.com/Sureiamdiamond/amountly.git
cd amountly
flutter pub get
flutter test
```

The demo app has no platform folders in git. Create the one you need, git
ignores it:

```bash
cd example
flutter create --platforms web --project-name amountly_example .
flutter run -d chrome
```

## Find your way

| Where | What |
| --- | --- |
| [`money_words_field.dart`](../lib/src/money_words_field.dart) | The field |
| [`money_field_controller.dart`](../lib/src/money_field_controller.dart) | Reads and sets the value from code |
| [`number_to_words.dart`](../lib/src/number_to_words.dart) | Amounts to words |
| [`amount_reader.dart`](../lib/src/amount_reader.dart) | Words, short forms and pasted text to amounts |
| [`number_names.dart`](../lib/src/number_names.dart) | The number words both of them use |
| [`currency.dart`](../lib/src/currency.dart) | The built-in currencies |
| [`example/lib/main.dart`](../example/lib/main.dart) | The live demo |
| [`tool/demo/index.html`](../tool/demo/index.html) | The loading screen of the live demo |
| [`tool/screenshots`](../tool/screenshots) | Renders the images and GIFs of the README |

### Teach the reader a spelling

People write «پونصد» and `fourty`. Such spellings are in the small maps `_ones`,
`_tens`, `_hundreds` and `_scales` of `amount_reader.dart`. Add yours there, and
a line with the text and its amount to `test/amount_reader_test.dart`.

### Add a currency

1. Add it to `currency.dart` and to the list `Currency.common` there.
2. If people also call it something else, add that to `_nicknames` in
   `amount_reader.dart`.
3. Run `flutter test`. The tests spell and read back every currency in both
   languages.
4. Update the list of currencies in the README.

## Open a pull request

```bash
dart format .
flutter analyze --no-fatal-infos
flutter test
```

- Add a test for what you change.
- Describe it at the top of `CHANGELOG.md`.
- Attach a screenshot if the look changes.

CI runs the same commands, and the tests once more on Flutter 3.19.6, the oldest
version Amountly supports.

## Release a version

For maintainers:

1. Set the version in `pubspec.yaml` and in the install section of both READMEs,
   and write its section in `CHANGELOG.md`.
2. Push to `main`. When the tests pass, CI creates the GitHub release and its tag
   from the changelog.
3. Run `flutter pub publish`.
