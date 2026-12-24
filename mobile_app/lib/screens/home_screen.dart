import 'package:material_ui/material_ui.dart';

import '../services/api_client.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'detect_screen.dart';
import 'scan_history_screen.dart';

class HomeScreen extends StatefulWidget {
  final ApiClient api;
  final Map<String, dynamic> user;
  final VoidCallback onLogout;
  final VoidCallback onSessionExpired;
  final bool busy;

  const HomeScreen({
    super.key,
    required this.api,
    required this.user,
    required this.onLogout,
    required this.onSessionExpired,
    required this.busy,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  int _dashboardRevision = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AgroCare AI'),
        backgroundColor: AppTheme.forest,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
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
            ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Icon(
                  Icons.account_circle_outlined,
                  color: AppTheme.green,
                  size: 72,
                ),
                const SizedBox(height: 24),
                const Text(
                  'My account',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.forest,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.user['full_name'] as String,
                  style: const TextStyle(fontSize: 22),
                ),
                const SizedBox(height: 8),
                Text(widget.user['email'] as String),
                const SizedBox(height: 28),
                FilledButton(
                  key: const ValueKey('logout'),
                  onPressed: widget.busy ? null : widget.onLogout,
                  child: Text(widget.busy ? 'Signing out...' : 'Sign out'),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: widget.busy
            ? null
            : (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            label: 'Detect',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
