import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';

class AppLanguageScope extends InheritedWidget {
  final String language;
  final bool busy;
  final ValueChanged<String> onChanged;

  const AppLanguageScope({
    super.key,
    required this.language,
    required this.busy,
    required this.onChanged,
    required super.child,
  });

  static AppLanguageScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLanguageScope>();

  @override
  bool updateShouldNotify(AppLanguageScope oldWidget) =>
      language != oldWidget.language ||
      busy != oldWidget.busy ||
      onChanged != oldWidget.onChanged;
}

class LanguageMenuButton extends StatelessWidget {
  final bool enabled;

  const LanguageMenuButton({super.key, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final scope = AppLanguageScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();

    return PopupMenuButton<String>(
      key: const ValueKey('languageMenu'),
      tooltip: AppStrings.of(context).t('mobile.language'),
      icon: const Icon(Icons.language),
      enabled: enabled && !scope.busy,
      initialValue: scope.language,
      onSelected: scope.onChanged,
      itemBuilder: (context) => [
        for (final entry in AppStrings.languageNames.entries)
          CheckedPopupMenuItem<String>(
            key: ValueKey('language-${entry.key}'),
            value: entry.key,
            checked: scope.language == entry.key,
            child: Text(entry.value),
          ),
      ],
    );
  }
}

class LanguageSetupScreen extends StatelessWidget {
  final bool busy;
  final ValueChanged<String> onSelected;

  const LanguageSetupScreen({
    super.key,
    required this.busy,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.eco_rounded, size: 56),
                  const SizedBox(height: 16),
                  Text(
                    'AgroCare AI',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  for (final language in AppStrings.languageNames.keys)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        AppStrings(language).t('mobile.setup'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 20),
                  for (final entry in AppStrings.languageNames.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FilledButton(
                        key: ValueKey('choose-${entry.key}'),
                        onPressed: busy ? null : () => onSelected(entry.key),
                        child: Text(entry.value),
                      ),
                    ),
                  if (busy) const Center(child: CircularProgressIndicator()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
