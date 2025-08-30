import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:capstone_proj/localization/app_localizations.dart';
import 'package:capstone_proj/providers/language_provider.dart';

class LanguageTestPage extends StatelessWidget {
  const LanguageTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final appLocalizations = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(appLocalizations?.translate('language') ?? 'Language Test'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              appLocalizations?.translate('hello') ?? 'Hello',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 20),
            Text(
              appLocalizations?.translate('welcome') ?? 'Welcome',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 40),
            ...languageProvider.languagesList.map((language) {
              final code = language['code'] ?? '';
              final name = language['name'] ?? code;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: ElevatedButton(
                  onPressed: () {
                    languageProvider.setLanguage(Locale(code));
                  },
                  child: Text('$name ($code)'),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
