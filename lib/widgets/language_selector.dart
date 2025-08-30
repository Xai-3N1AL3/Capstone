import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:capstone_proj/providers/language_provider.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      onSelected: (languageCode) async {
        await languageProvider.setLanguage(Locale(languageCode));
      },
      itemBuilder: (BuildContext context) {
        return languageProvider.languagesList.map((language) {
          return PopupMenuItem<String>(
            value: language['code'],
            child: Text(language['name'] ?? ''),
          );
        }).toList();
      },
    );
  }
}
