import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../widgets/language_selector.dart';
import '../models/account_profile.dart';
import '../services/api_client.dart';
import 'account_screen.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'detect_screen.dart';
import 'scan_history_screen.dart';

class HomeScreen extends StatefulWidget {
  final ApiClient api;
  final Map<String, dynamic> user;
  final VoidCallback onLogout;
  final VoidCallback onSessionExpired;
  final ValueChanged<AccountProfile> onProfileUpdated;
  final ValueChanged<String> onReauthenticationRequired;
  final bool busy;

  const HomeScreen({
    super.key,
    required this.api,
    required this.user,
    required this.onLogout,
    required this.onSessionExpired,
    required this.onProfileUpdated,
    required this.onReauthenticationRequired,
    required this.busy,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  int _dashboardRevision = 0;
  bool _accountBusy = false;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('AgroCare AI'),
        backgroundColor: AppTheme.forest,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [LanguageMenuButton(enabled: !widget.busy && !_accountBusy)],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            KeyedSubtree(
              key: ValueKey(_dashboardRevision),
              child: DashboardScreen(
                api: widget.api,
                fullName: widget.user['full_name'] as String,
                onSessionExpired: widget.onSessionExpired,
              ),
            ),
            DetectScreen(
              api: widget.api,
              onSessionExpired: widget.onSessionExpired,
              onScanSaved: () {
                if (!mounted) return;

                setState(() {
                  _dashboardRevision++;
                });
              },
            ),
            ScanHistoryScreen(
              api: widget.api,
              onSessionExpired: widget.onSessionExpired,
              active: _index == 2,
              revision: _dashboardRevision,
            ),
            AccountScreen(
              api: widget.api,
              active: _index == 3,
              busy: widget.busy,
              onProfileUpdated: widget.onProfileUpdated,
              onSessionExpired: widget.onSessionExpired,
              onReauthenticationRequired: widget.onReauthenticationRequired,
              onLogout: widget.onLogout,
              onMutationBusyChanged: (busy) {
                if (!mounted) return;

                setState(() {
                  _accountBusy = busy;
                });
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: widget.busy || _accountBusy
            ? null
            : (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            label: strings.t('mobile.dashboard'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.camera_alt_outlined),
            label: strings.t('mobile.detect'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: strings.t('mobile.history'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: strings.t('mobile.account'),
          ),
        ],
      ),
    );
  }
}
