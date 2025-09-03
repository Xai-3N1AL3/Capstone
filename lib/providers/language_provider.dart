import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' show Locale;
import 'package:flutter/foundation.dart';
import 'dart:async';

class LanguageProvider with ChangeNotifier {
  bool _mounted = true;
  
  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }
  
  bool get mounted => _mounted;
  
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
    // Initialize with default locale
    _locale = const Locale('en');
    // Then try to load saved language
    loadSavedLanguage();
  }

  Future<void> loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString(_languageKey) ?? 'en';
      
      if (_supportedLanguages.containsKey(languageCode)) {
        _locale = Locale(languageCode);
        debugPrint('Loaded saved language: $languageCode');
      } else {
        _locale = const Locale('en');
        debugPrint('Unsupported language code: $languageCode, falling back to English');
      }
    } catch (e) {
      debugPrint('Error loading saved language: $e');
      _locale = const Locale('en');
    }
    
    _isInitialized = true;
    if (mounted) {
      notifyListeners();
    }
  }
  
  // Method to change language
  Future<void> setLanguage(Locale locale) async {
    if (!_supportedLanguages.containsKey(locale.languageCode)) {
      debugPrint('Unsupported language: ${locale.languageCode}');
      return;
    }
    
    _locale = locale;
    debugPrint('Setting language to: ${locale.languageCode}');
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, locale.languageCode);
      debugPrint('Saved language preference: ${locale.languageCode}');
    } catch (e) {
      debugPrint('Error saving language preference: $e');
    }
    
    if (mounted) {
      notifyListeners();
    }
  }
}
