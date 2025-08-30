import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' show Locale;
import 'package:flutter/foundation.dart';

class LanguageProvider with ChangeNotifier {
  static const String _languageKey = 'app_language';
  Locale _locale = const Locale('en');
  bool _isInitialized = false;

  // Supported languages with their display names
  static const Map<String, String> _supportedLanguages = {
    'en': 'English',
    'es': 'Español',
    'fil': 'Filipino',
    'zh': '中文',
    'ja': '日本語',
  };

  // Get list of supported locales
  static List<Locale> get supportedLocales {
    return _supportedLanguages.keys.map((language) => Locale(language)).toList();
  }

  // Get current language name
  String get currentLanguageName => _supportedLanguages[_locale.languageCode] ?? 'English';

  // Get all languages as a list of maps with code and name
  List<Map<String, String>> get languagesList {
    return _supportedLanguages.entries
        .map((entry) => {'code': entry.key, 'name': entry.value})
        .toList();
  }

  bool get isInitialized => _isInitialized;
  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;

  LanguageProvider() {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString(_languageKey) ?? 'en';
      _locale = Locale(languageCode);
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      _locale = const Locale('en');
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setLanguage(Locale locale) async {
    if (!_supportedLanguages.containsKey(locale.languageCode)) {
      _locale = const Locale('en');
    } else {
      _locale = locale;
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, _locale.languageCode);
  }
}
