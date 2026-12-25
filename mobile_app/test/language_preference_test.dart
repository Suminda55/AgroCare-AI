import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:agrocare_ai/l10n/app_strings.dart';
import 'package:agrocare_ai/l10n/app_translations.dart';
import 'package:agrocare_ai/l10n/language_preference.dart';
import 'package:agrocare_ai/main.dart';

class MemoryLanguagePreference implements LanguagePreference {
  String? saved;
  int writes = 0;
  bool failWrites = false;

  MemoryLanguagePreference([this.saved]);

  @override
  Future<String?> read() async => saved;

  @override
  Future<void> write(String language) async {
    writes++;
    if (failWrites) throw StateError('Mock preference storage unavailable');
    saved = language;
  }
}

void main() {
  test('All language dictionaries contain the same keys', () {
    final english = appTranslations['en']!.keys.toSet();
    expect(english.length, greaterThan(240));
    for (final language in ['si', 'ta']) {
      expect(appTranslations[language]!.keys.toSet(), english);
      expect(
        AppStrings(language).t('mobile.welcome'),
        isNot(const AppStrings('en').t('mobile.welcome')),
      );
    }
  });

  testWidgets('First launch selects and saves Sinhala', (tester) async {
    final preference = MemoryLanguagePreference();
    await tester.pumpWidget(AgroCareApp(languagePreference: preference));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('choose-en')), findsOneWidget);
    expect(find.byKey(const ValueKey('choose-si')), findsOneWidget);
    expect(find.byKey(const ValueKey('choose-ta')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('choose-si')));
    await tester.pumpAndSettle();

    expect(preference.saved, 'si');
    expect(preference.writes, 1);
    expect(
      find.text(const AppStrings('si').t('mobile.welcome')),
      findsOneWidget,
    );
  });

  testWidgets('Saved Tamil preference skips the first-launch screen', (
    tester,
  ) async {
    final preference = MemoryLanguagePreference('ta');
    await tester.pumpWidget(AgroCareApp(languagePreference: preference));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('choose-ta')), findsNothing);
    expect(
      find.text(const AppStrings('ta').t('mobile.welcome')),
      findsOneWidget,
    );
    expect(preference.writes, 0);
  });

  testWidgets('Unsupported saved preference requires selection', (
    tester,
  ) async {
    final preference = MemoryLanguagePreference('unsupported');
    await tester.pumpWidget(AgroCareApp(languagePreference: preference));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('choose-en')), findsOneWidget);
    expect(preference.writes, 0);
  });

  testWidgets('Language switching preserves entered login values', (
    tester,
  ) async {
    final preference = MemoryLanguagePreference('en');
    await tester.pumpWidget(AgroCareApp(languagePreference: preference));
    await tester.pumpAndSettle();

    final email = find.byKey(const ValueKey('email'));
    await tester.ensureVisible(email);
    await tester.enterText(email, 'synthetic@example.test');
    await tester.pumpAndSettle();

    final menu = find.byKey(const ValueKey('languageMenu'));
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-ta')));
    await tester.pumpAndSettle();

    expect(preference.saved, 'ta');
    expect(
      tester.widget<TextFormField>(email).controller!.text,
      'synthetic@example.test',
    );
    expect(
      find.text(const AppStrings('ta').t('mobile.welcome')),
      findsOneWidget,
    );
  });

  testWidgets('Storage failure allows a temporary choice', (tester) async {
    final preference = MemoryLanguagePreference()..failWrites = true;
    await tester.pumpWidget(AgroCareApp(languagePreference: preference));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('choose-si')));
    await tester.pumpAndSettle();

    expect(preference.saved, isNull);
    expect(
      find.text(const AppStrings('si').t('mobile.welcome')),
      findsOneWidget,
    );
    expect(
      find.text(const AppStrings('si').t('mobile.save_failed')),
      findsOneWidget,
    );
  });
}
