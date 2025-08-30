import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_localizations.dart';
import '../providers/language_provider.dart';

extension LocalizationExtension on BuildContext {
  String translate(String key) {
    final appLocalizations = AppLocalizations.of(this);
    if (appLocalizations == null) {
      debugPrint('Localization not found for key: $key');
      return key;
    }
    return appLocalizations.translate(key) ?? key;
  }

  Locale get currentLocale {
    final languageProvider = Provider.of<LanguageProvider>(this, listen: false);
    return languageProvider.locale;
  }

  Future<void> setLocale(Locale locale) async {
    final languageProvider = Provider.of<LanguageProvider>(this, listen: false);
    await languageProvider.setLanguage(locale);
  }
}
