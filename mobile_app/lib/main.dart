import 'package:material_ui/material_ui.dart';

import 'services/api_client.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const AgroCareApp());
}

class AgroCareApp extends StatefulWidget {
  final ApiClient? api;
  final String? apiBaseUrl;

  const AgroCareApp({super.key, this.api, this.apiBaseUrl});

  @override
  State<AgroCareApp> createState() => _AgroCareAppState();
}

class _AgroCareAppState extends State<AgroCareApp> {
  late final ApiClient _api;
  bool _apiConfigured = false;

  Map<String, dynamic>? _user;
  String? _message;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    try {
      _api = widget.api ?? ApiClient(baseUrl: widget.apiBaseUrl);
      _apiConfigured = true;
    } on ApiException {
      _apiConfigured = false;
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
      home: !_apiConfigured
          ? const Scaffold(
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.settings_outlined, size: 48),
                        SizedBox(height: 20),
                        Text(
                          'Configuration required',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'A valid server address is required. '
                          'Please contact the AgroCare AI administrator.',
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
