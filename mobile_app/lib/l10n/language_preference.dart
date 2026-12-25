import 'package:shared_preferences/shared_preferences.dart';

abstract interface class LanguagePreference {
  Future<String?> read();
  Future<void> write(String language);
}

class SharedLanguagePreference implements LanguagePreference {
  const SharedLanguagePreference();

  static const key = 'agrocare_locale_v1';

  @override
  Future<String?> read() => SharedPreferencesAsync().getString(key);

  @override
  Future<void> write(String language) =>
      SharedPreferencesAsync().setString(key, language);
}
