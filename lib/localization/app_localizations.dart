import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;
  Map<String, String>? _localizedStrings;

  AppLocalizations(this.locale);

  // Helper method to keep the code in the widgets concise
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // Static member to have a simple access to the delegate from the MaterialApp
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    debugPrint('Loading localization for locale: ${locale.languageCode}');
    
    // First try to load the specific language file (e.g., en-US.json)
    String languagePath = 'assets/localization/${locale.languageCode}${locale.countryCode != null ? '_${locale.countryCode}' : ''}.json';
    debugPrint('Trying to load: $languagePath');
    
    try {
      String jsonString = await rootBundle.loadString(languagePath);
      _processJsonString(jsonString);
      debugPrint('Successfully loaded specific localization: $languagePath');
      return true;
    } catch (e) {
      debugPrint('Failed to load specific localization ($languagePath): $e');
    }
    
    // If specific language file not found, try the general language code (e.g., en.json)
    String generalPath = 'assets/localization/${locale.languageCode}.json';
    if (generalPath != languagePath) {
      debugPrint('Trying to load general localization: $generalPath');
      try {
        String jsonString = await rootBundle.loadString(generalPath);
        _processJsonString(jsonString);
        debugPrint('Successfully loaded general localization: $generalPath');
        return true;
      } catch (e) {
        debugPrint('Failed to load general localization ($generalPath): $e');
      }
    }
    
    // If all else fails, fall back to English
    if (locale.languageCode != 'en') {
      debugPrint('Falling back to English localization');
      try {
        String jsonString = await rootBundle.loadString('assets/localization/en.json');
        _processJsonString(jsonString);
        debugPrint('Successfully loaded fallback English localization');
        return true;
      } catch (e) {
        debugPrint('Critical: Failed to load fallback English localization: $e');
      }
    }
    
    debugPrint('No localization files could be loaded');
    _localizedStrings = {}; // Initialize with empty map to prevent null errors
    return false;
  }
  
  void _processJsonString(String jsonString) {
    try {
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      _localizedStrings = jsonMap.map((key, value) {
        if (value is String) {
          return MapEntry(key, value);
        }
        return MapEntry(key, value.toString());
      });
    } catch (e) {
      debugPrint('Error processing JSON: $e');
      _localizedStrings = {};
    }
  }

  // This method will be called from every widget which needs a localized text
  String? translate(String key) {
    if (key.isEmpty) return key;
    
    // Try exact match first
    var translation = _localizedStrings?[key];
    
    // If not found, try case-insensitive match
    if (translation == null && _localizedStrings != null) {
      final lowerKey = key.toLowerCase();
      final matchingKey = _localizedStrings!.keys.firstWhere(
        (k) => k.toLowerCase() == lowerKey,
        orElse: () => key,
      );
      
      if (matchingKey != key) {
        translation = _localizedStrings![matchingKey];
      }
    }
    
    return translation ?? key; // Return the key if no translation found
  }
}

// LocalizationsDelegate is a factory for a set of localized resources
class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale? locale) {
    if (locale == null) return false;
    
    // Check if language code is supported
    final isSupported = ['en', 'es', 'fil', 'zh', 'ja'].contains(locale.languageCode);
    debugPrint('Locale ${locale.languageCode} is ${isSupported ? '' : 'not '}supported');
    
    return isSupported;
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    debugPrint('Loading localizations for locale: $locale');
    
    // Create an instance of AppLocalizations
    AppLocalizations localizations = AppLocalizations(locale);
    
    try {
      // Try to load the translations
      bool loaded = await localizations.load();
      debugPrint('Localization loading ${loaded ? 'succeeded' : 'failed'} for locale: $locale');
      
      if (!loaded) {
        debugPrint('Falling back to English (en)');
        // If loading failed, try with English locale
        final fallbackLocalizations = AppLocalizations(const Locale('en'));
        await fallbackLocalizations.load();
        return fallbackLocalizations;
      }
      
      return localizations;
    } catch (e) {
      debugPrint('Error loading localizations for $locale: $e');
      // Return English as fallback
      final fallbackLocalizations = AppLocalizations(const Locale('en'));
      await fallbackLocalizations.load();
      return fallbackLocalizations;
    }
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
