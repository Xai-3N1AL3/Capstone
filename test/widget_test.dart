// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:capstone_proj/main.dart';
import 'package:capstone_proj/providers/language_provider.dart';

void main() {
  testWidgets('App should load', (WidgetTester tester) async {
    // Create a test language provider
    final languageProvider = LanguageProvider();
    
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: languageProvider,
        child: MyApp(languageProvider: languageProvider),
      ),
    );

    // Verify that the app starts
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
