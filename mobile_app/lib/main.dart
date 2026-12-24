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

  const AgroCareApp({super.key, this.api});

  @override
  State<AgroCareApp> createState() => _AgroCareAppState();
}

class _AgroCareAppState extends State<AgroCareApp> {
  late final ApiClient _api;

  Map<String, dynamic>? _user;
  String? _message;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? ApiClient();
  }

  @override
  void dispose() {
    if (widget.api == null) {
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
      home: _user == null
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
