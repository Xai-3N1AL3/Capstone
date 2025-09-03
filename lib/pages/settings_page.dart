import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import '../services/user_service.dart';
import '../providers/language_provider.dart';
import '../localization/app_localizations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class CustomPadding extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const CustomPadding({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(padding: padding, child: child);
  }
}

Widget _buildSettingItem(
  BuildContext context, {
  required IconData icon,
  required String title,
  required VoidCallback onTap,
  Color? iconColor,
  Color? titleColor,
}) {
  return ListTile(
    leading: Icon(icon, color: iconColor ?? Theme.of(context).primaryColor),
    title: Text(
      title,
      style: TextStyle(
        color: titleColor ?? Colors.black87,
        fontWeight: FontWeight.w500,
      ),
    ),
    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
  );
}

Widget _buildDivider() {
  return const Divider(
    height: 1,
    thickness: 1,
    indent: 20,
    endIndent: 20,
    color: Color(0xFFEEEEEE),
  );
}

class SettingsPage extends StatelessWidget {
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingsPage({super.key, this.trailing, this.onTap});

  Future<void> _showLanguageDialog(
    BuildContext context,
    LanguageProvider languageProvider,
  ) async {
    try {
      String? selectedLanguageCode = languageProvider.languageCode;
      final appLocalizations = AppLocalizations.of(context);

      final result = await showDialog<String>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(
              appLocalizations?.translate('select_language') ??
                  'Select Language',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: languageProvider.languagesList.map<Widget>((entry) {
                    final code = entry['code'] ?? '';
                    final name = entry['name'] ?? code;
                    return RadioListTile<String>(
                      title: Text(name),
                      value: code,
                      groupValue: selectedLanguageCode,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedLanguageCode = value);
                        }
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(appLocalizations?.translate('cancel') ?? 'CANCEL'),
              ),
              ElevatedButton(
                onPressed: selectedLanguageCode != null
                    ? () => Navigator.pop(context, selectedLanguageCode)
                    : null,
                child: Text(appLocalizations?.translate('ok') ?? 'OK'),
              ),
            ],
          ),
        ),
      );

      if (result != null && context.mounted) {
        await languageProvider.setLanguage(Locale(result));
        // Show success message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                appLocalizations?.translate('language_changed') ?? 'Language updated',
              ),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final appLocalizations = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          appLocalizations?.translate('delete_account_confirmation_title') ??
              'Delete Account',
        ),
        content: Text(
          appLocalizations?.translate('delete_account_confirmation_message') ??
              'Are you sure you want to delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(appLocalizations?.translate('cancel') ?? 'CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              appLocalizations?.translate('delete') ?? 'DELETE',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await UserService.deleteAccount();
        if (context.mounted) {
          if (response['success'] == true) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (route) => false,
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  response['message'] ??
                      'Failed to delete account. Please try again.',
                ),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        }
      }
    }
  }

  Future<void> _launchEmailSupport() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@chaopancity.com',
      query: 'subject=App Support&body=Hello Support Team,',
    );

    if (kIsWeb) {
      await launchUrl(emailLaunchUri, mode: LaunchMode.externalApplication);
    } else {
      final canLaunch = await canLaunchUrl(emailLaunchUri);
      if (canLaunch) {
        await launchUrl(emailLaunchUri);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appLocalizations = AppLocalizations.of(context);
    
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, _) {
        // Force rebuild when locale changes
        final locale = Localizations.localeOf(context);
        final _ = locale.languageCode; // Force rebuild on locale change

        return Scaffold(
          backgroundColor: const Color(
            0xFFE9C46A,
          ), // Match profile page background
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              appLocalizations?.translate('settings') ?? 'Settings',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                children: [
                  // Logo
                  Image.asset('asset/logo.jpg', height: 120),
                  const SizedBox(height: 30),

                  // Settings Section
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        _buildSettingItem(
                          context,
                          icon: Icons.language,
                          title:
                              appLocalizations?.translate('language') ??
                              'Language',
                          onTap: () =>
                              _showLanguageDialog(context, languageProvider),
                        ),
                        _buildDivider(),
                        _buildSettingItem(
                          context,
                          icon: Icons.notifications,
                          title:
                              appLocalizations?.translate('notifications') ??
                              'Notifications',
                          onTap: () {},
                        ),
                        _buildDivider(),
                        _buildSettingItem(
                          context,
                          icon: Icons.privacy_tip,
                          title:
                              appLocalizations?.translate('privacy') ??
                              'Privacy',
                          onTap: () {},
                        ),
                        _buildDivider(),
                        _buildSettingItem(
                          context,
                          icon: Icons.help_outline,
                          title:
                              appLocalizations?.translate('help') ??
                              'Help & Support',
                          onTap: _launchEmailSupport,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Account Actions Section
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        _buildSettingItem(
                          context,
                          icon: Icons.email_outlined,
                          title:
                              appLocalizations?.translate('contact_support') ??
                              'Contact Support',
                          onTap: _launchEmailSupport,
                        ),
                        _buildDivider(),
                        _buildSettingItem(
                          context,
                          icon: Icons.logout,
                          title:
                              appLocalizations?.translate('sign_out') ??
                              'Sign Out',
                          onTap: () async {
                            try {
                              // Clear all auth-related data
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.remove('token');
                              await prefs.remove('current_user');

                              // Navigate to login page and remove all routes
                              if (context.mounted) {
                                Navigator.of(
                                  context,
                                  rootNavigator: true,
                                ).pushNamedAndRemoveUntil(
                                  '/login',
                                  (route) => false,
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      appLocalizations?.translate(
                                            'error_signing_out',
                                          ) ??
                                          'Error signing out. Please try again.',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        _buildDivider(),
                        _buildSettingItem(
                          context,
                          icon: Icons.delete_forever,
                          title:
                              appLocalizations?.translate('delete_account') ??
                              'Delete Account',
                          titleColor: Colors.red,
                          iconColor: Colors.red,
                          onTap: () => _deleteAccount(context),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Version Info
                  Text(
                    '${appLocalizations?.translate('version') ?? 'Version'} 1.0.0',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
