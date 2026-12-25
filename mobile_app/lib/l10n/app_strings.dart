import 'package:material_ui/material_ui.dart';

import 'app_translations.dart';

class AppStrings {
  static const supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
    Locale('ta'),
  ];

  static const languageNames = <String, String>{
    'en': 'English',
    'si': 'සිංහල',
    'ta': 'தமிழ்',
  };

  final String language;

  const AppStrings(this.language);

  static bool supports(String? language) => languageNames.containsKey(language);

  static AppStrings of(BuildContext context) {
    return AppStrings(
      Localizations.maybeLocaleOf(context)?.languageCode ?? 'en',
    );
  }

  String t(String key, [Map<String, Object> values = const {}]) {
    final template =
        appTranslations[language]?[key] ?? appTranslations['en']?[key] ?? key;
    return template.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (match) => values[match.group(1)]?.toString() ?? match.group(0)!,
    );
  }

  // Display known application messages without changing API contracts.
  String authMessage(String message) {
    for (final key in const [
      'mobile.created',
      'mobile.expired',
      'mobile.signed_out',
      'mobile.logout_unconfirmed',
    ]) {
      if (appTranslations['en']![key] == message) return t(key);
    }
    if (language != 'en') {
      for (final entry in appTranslations['en']!.entries) {
        if ((entry.key.startsWith('auth.') ||
                entry.key.startsWith('profile.') ||
                entry.key.startsWith('mobile.account_')) &&
            entry.value == message) {
          return t(entry.key);
        }
      }
    }
    return message;
  }
}
