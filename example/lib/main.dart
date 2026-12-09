// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:amountly/amountly.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amountly',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Vazirmatn',
        colorSchemeSeed: const Color(0xFF1B6EF3),
      ),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  final _formKey = GlobalKey<FormState>();
  final _controller = MoneyFieldController(currency: Currency.usd);
  WordsLanguage _language = WordsLanguage.en;
  String? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final money = _controller.money!;
    setState(() {
      _result = '$money\n${money.toWords(language: _language)}\n'
          'API: ${money.toApiString()} ${money.currency.code}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final fa = _language == WordsLanguage.fa;
    return Directionality(
      textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(fa ? 'انتقال وجه' : 'Send money')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<WordsLanguage>(
                segments: const [
                  ButtonSegment(
                    value: WordsLanguage.en,
                    label: Text('English'),
                  ),
                  ButtonSegment(value: WordsLanguage.fa, label: Text('فارسی')),
                ],
                selected: {_language},
                onSelectionChanged: (s) => setState(() => _language = s.first),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: MoneyWordsField(
                  controller: _controller,
                  language: _language,
                  isRequired: true,
                  min: Currency.usd.of(1),
                  max: Currency.usd.of(100000),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: Text(fa ? 'تأیید' : 'Confirm'),
              ),
              if (_result != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(_result!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
