import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:capstone_proj/services/user_service.dart';
import 'package:capstone_proj/providers/language_provider.dart';
import 'package:capstone_proj/localization/app_localizations.dart';
import 'package:capstone_proj/pages/Login.dart';
import 'package:capstone_proj/category_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Create and initialize the language provider
  final languageProvider = LanguageProvider();
  await languageProvider.loadSavedLanguage();
  
  runApp(MyApp(languageProvider: languageProvider));
}

class MyApp extends StatelessWidget {
  final LanguageProvider languageProvider;
  
  const MyApp({super.key, required this.languageProvider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: languageProvider,
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, _) {
          // Force rebuild when locale changes
          final locale = languageProvider.locale;
          
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', 'US'),
              Locale('es', 'ES'),
              Locale('fil', 'PH'),
              Locale('zh', 'CN'),
              Locale('ja', 'JP'),
            ],
            localeResolutionCallback: (deviceLocale, supportedLocales) {
              // If device locale is not set, use the app's current locale
              if (deviceLocale == null) return languageProvider.locale;
              
              // Check if the device locale is supported
              for (final supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == deviceLocale.languageCode) {
                  return deviceLocale;
                }
              }
              
              // If device locale is not supported, use the app's current locale
              return languageProvider.locale;
            },
            onUnknownRoute: (settings) => MaterialPageRoute(
              builder: (context) => Scaffold(
                body: Center(
                  child: Text(AppLocalizations.of(context)?.translate('page_not_found') ?? 'Page not found'),
                ),
              ),
            ),
            onGenerateTitle: (context) => AppLocalizations.of(context)!.translate('app_title')!,
            theme: ThemeData(
              primarySwatch: Colors.amber,
              visualDensity: VisualDensity.adaptivePlatformDensity,
            ),
            // Use AuthWrapper to handle authentication flow
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final isLoggedIn = await UserService.isLoggedIn();
    setState(() {
      _isLoggedIn = isLoggedIn;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Return an empty container while checking auth status
    if (_isLoading) {
      return const Scaffold(
        body: SizedBox.shrink(),
      );
    }

    // Once auth check is complete, show the appropriate screen
    if (_isLoggedIn) {
      return const CategoryPage();
    } else {
      return const LoginScreen();
    }
  }
}



