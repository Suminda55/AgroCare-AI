import 'package:material_ui/material_ui.dart';

import 'l10n/app_strings.dart';
import 'l10n/language_preference.dart';
import 'widgets/language_selector.dart';
import 'services/api_client.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const AgroCareApp(languagePreference: SharedLanguagePreference()));
}

class AgroCareApp extends StatefulWidget {
  final ApiClient? api;
  final String? apiBaseUrl;
  final LanguagePreference? languagePreference;

  const AgroCareApp({
    super.key,
    this.api,
    this.apiBaseUrl,
    this.languagePreference,
  });

  @override
  State<AgroCareApp> createState() => _AgroCareAppState();
}

class _AgroCareAppState extends State<AgroCareApp> {
  late final ApiClient _api;
  bool _apiConfigured = false;

  Map<String, dynamic>? _user;
  String? _message;
  bool _loggingOut = false;
  String _language = 'en';
  bool _loadingLanguage = false;
  bool _needsLanguage = false;
  bool _savingLanguage = false;
  bool _languagePersisted = false;
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    try {
      _api = widget.api ?? ApiClient(baseUrl: widget.apiBaseUrl);
      _apiConfigured = true;
    } on ApiException {
      _apiConfigured = false;
    }
    if (widget.languagePreference != null) {
      _loadingLanguage = true;
      _restoreLanguage();
    }
  }

  Future<void> _restoreLanguage() async {
    String? saved;
    try {
      saved = await widget.languagePreference!.read();
    } catch (_) {
      // A storage failure must not prevent the user opening the app.
    }
    if (!mounted) return;
    setState(() {
      _loadingLanguage = false;
      _needsLanguage = !AppStrings.supports(saved);
      if (!_needsLanguage) {
        _language = saved!;
        _languagePersisted = true;
      }
    });
  }

  Future<void> _changeLanguage(String language) async {
    if (_savingLanguage || !AppStrings.supports(language)) return;
    if (!_needsLanguage && _languagePersisted && language == _language) return;

    setState(() => _savingLanguage = true);
    var saved = true;
    try {
      await widget.languagePreference!.write(language);
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;

    setState(() {
      _language = language;
      _needsLanguage = false;
      _savingLanguage = false;
      _languagePersisted = saved;
    });

    if (!saved) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _messenger.currentState?.showSnackBar(
          SnackBar(
            content: Text(AppStrings(_language).t('mobile.save_failed')),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    if (_apiConfigured && widget.api == null) {
      _api.dispose();
    }
    super.dispose();
  }

  void _sessionExpired() {
    if (!mounted) return;

    setState(() {
      _user = null;
      _message = 'Session expired. Please sign in again.';
    });
  }

  Future<void> _logout() async {
    if (_loggingOut) return;

    setState(() => _loggingOut = true);

    String message;

    try {
      await _api.logout();
      message = 'Signed out successfully.';
    } on ApiException {
      message = 'Signed out locally. Server logout not confirmed.';
    }

    if (!mounted) return;

    setState(() {
      _user = null;
      _message = message;
      _loggingOut = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroCare AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: Locale(_language),
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      scaffoldMessengerKey: _messenger,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        if (widget.languagePreference == null) return content;
        return AppLanguageScope(
          language: _language,
          busy: _savingLanguage,
          onChanged: _changeLanguage,
          child: content,
        );
      },
      home: _loadingLanguage
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _needsLanguage
          ? LanguageSetupScreen(
              busy: _savingLanguage,
              onSelected: _changeLanguage,
            )
          : !_apiConfigured
          ? Scaffold(
              appBar: AppBar(actions: const [LanguageMenuButton()]),
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.settings_outlined, size: 48),
                        const SizedBox(height: 20),
                        Text(
                          AppStrings(_language).t('mobile.configuration'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppStrings(_language).t('mobile.configuration_help'),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : _user == null
          ? AuthScreen(
              api: _api,
              initialMessage: _message,
              onAuthenticated: (user) {
                setState(() {
                  _user = user;
                  _message = null;
                });
              },
            )
          : HomeScreen(
              api: _api,
              onSessionExpired: _sessionExpired,
              onProfileUpdated: (profile) {
                if (!mounted ||
                    !_api.isAuthenticated ||
                    _user?['user_id'] != profile.userId) {
                  return;
                }

                setState(() {
                  _user = profile.toUserMap();
                });
              },
              onReauthenticationRequired: (message) {
                if (!mounted) return;

                setState(() {
                  _user = null;
                  _message = message;
                  _loggingOut = false;
                });
              },
              user: _user!,
              busy: _loggingOut,
              onLogout: _logout,
            ),
    );
  }
}
