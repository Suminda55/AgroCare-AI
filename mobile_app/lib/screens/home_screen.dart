import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onLogout;
  final bool busy;

  const HomeScreen({
    super.key,
    required this.user,
    required this.onLogout,
    required this.busy,
  });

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
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.eco_rounded, color: AppTheme.green, size: 64),
            const SizedBox(height: 24),
            const Text('Welcome', style: TextStyle(fontSize: 22)),
            Text(
              user['full_name'] as String,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 8),
            Text(user['email'] as String),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('logout'),
              onPressed: busy ? null : onLogout,
              child: Text(busy ? 'Signing out...' : 'Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
