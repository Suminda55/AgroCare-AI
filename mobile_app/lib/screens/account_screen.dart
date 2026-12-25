import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show AutofillHints, TextInput;

import '../l10n/app_strings.dart';
import '../models/account_profile.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/password_length_guide.dart';

class AccountScreen extends StatefulWidget {
  final ApiClient api;
  final bool active;
  final bool busy;

  final ValueChanged<AccountProfile> onProfileUpdated;
  final VoidCallback onSessionExpired;
  final ValueChanged<String> onReauthenticationRequired;
  final VoidCallback onLogout;
  final ValueChanged<bool> onMutationBusyChanged;

  const AccountScreen({
    super.key,
    required this.api,
    required this.active,
    required this.busy,
    required this.onProfileUpdated,
    required this.onSessionExpired,
    required this.onReauthenticationRequired,
    required this.onLogout,
    required this.onMutationBusyChanged,
  });

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _nameController = TextEditingController();

  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  AccountProfile? _profile;

  String? _loadError;
  String? _nameMessage;
  String? _passwordMessage;

  bool _nameError = false;
  bool _loading = false;
  bool _mutating = false;
  bool _changingPassword = false;
  final Set<String> _visiblePasswords = {};

  bool get _disabled =>
      _loading || _mutating || widget.busy || !widget.api.isAuthenticated;

  @override
  void initState() {
    super.initState();

    if (widget.active) {
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant AccountScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if ((!widget.active && oldWidget.active) ||
        (widget.busy && !oldWidget.busy)) {
      TextInput.finishAutofillContext(shouldSave: false);

      _clearPasswords();

      _nameMessage = null;
      _passwordMessage = null;
    }

    if (widget.active && !oldWidget.active && !_loading && !_mutating) {
      _load();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();

    super.dispose();
  }

  void _clearPasswords() {
    _visiblePasswords.clear();

    _currentPassword.clear();
    _newPassword.clear();
    _confirmPassword.clear();
  }

  Future<void> _load() async {
    if (_loading || _mutating || widget.busy) {
      return;
    }

    setState(() {
      _loading = true;
      _loadError = null;
      _profile = null;
      _nameMessage = null;
      _passwordMessage = null;
      _clearPasswords();
    });

    try {
      final profile = await widget.api.getAccountProfile();

      if (!mounted || widget.busy) return;

      if (!widget.api.isAuthenticated) {
        widget.onSessionExpired();
        return;
      }

      setState(() {
        _profile = profile;

        _nameController.text = profile.fullName;
      });

      widget.onProfileUpdated(profile);
    } on ApiException catch (error) {
      if (!mounted || widget.busy) return;

      if (!widget.api.isAuthenticated) {
        widget.onSessionExpired();
        return;
      }

      setState(() {
        _loadError = error.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _beginMutation({required bool password}) {
    setState(() {
      _mutating = true;
      _changingPassword = password;
      _visiblePasswords.clear();
      _nameMessage = null;
      _passwordMessage = null;
    });

    widget.onMutationBusyChanged(true);
  }

  void _endMutation() {
    if (!mounted) return;

    setState(() {
      _mutating = false;
      _changingPassword = false;
    });

    widget.onMutationBusyChanged(false);
  }

  Future<void> _saveName() async {
    if (_disabled) return;

    final profile = _profile;
    if (profile == null) return;

    FocusScope.of(context).unfocus();

    final name = _nameController.text.trim();

    if (name.isEmpty || name.runes.length > 100) {
      setState(() {
        _nameError = true;

        _nameMessage = 'Enter a valid full name up to 100 characters.';
      });

      return;
    }

    if (name == profile.fullName) {
      setState(() {
        _nameError = false;
        _nameMessage = 'No changes to save.';
      });

      return;
    }

    _beginMutation(password: false);

    try {
      final updated = await widget.api.updateFullName(name);

      if (!mounted) return;

      if (!widget.api.isAuthenticated) {
        widget.onSessionExpired();
        return;
      }

      setState(() {
        _profile = updated;

        _nameController.text = updated.fullName;

        _nameError = false;
        _nameMessage = 'Profile updated successfully.';
      });

      widget.onProfileUpdated(updated);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (!widget.api.isAuthenticated) {
        widget.onSessionExpired();
        return;
      }

      setState(() {
        _nameError = true;
        _nameMessage = error.message;
      });
    } finally {
      _endMutation();
    }
  }

  Future<void> _changePassword() async {
    if (_disabled || _profile == null) return;

    FocusScope.of(context).unfocus();

    final current = _currentPassword.text;
    final next = _newPassword.text;
    final confirmation = _confirmPassword.text;

    String? validationError;

    if (current.isEmpty) {
      validationError = 'Enter your current password.';
    } else if (next.runes.length < 15 || next.runes.length > 128) {
      validationError = 'New password must contain 15 to 128 characters.';
    } else if (current == next) {
      validationError = 'Choose a different new password.';
    } else if (next != confirmation) {
      validationError = 'New passwords do not match.';
    }

    if (validationError != null) {
      setState(() {
        _passwordMessage = validationError;
      });

      return;
    }

    _beginMutation(password: true);

    // Keep fields obscured and disabled until the
    // server confirms or rejects the password change.
    try {
      await widget.api.changePassword(
        currentPassword: current,
        newPassword: next,
      );

      if (!mounted) return;

      TextInput.finishAutofillContext(shouldSave: true);

      widget.onReauthenticationRequired(
        'Password changed successfully. '
        'Sign in again with your new password.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;

      TextInput.finishAutofillContext(shouldSave: false);

      if (!widget.api.isAuthenticated) {
        widget.onReauthenticationRequired(
          'Your session has ended. '
          'The password change could not be confirmed. '
          'Please sign in again before trying another change.',
        );

        return;
      }

      setState(() {
        _passwordMessage = error.message;
      });
    } finally {
      _clearPasswordsIfMounted();
      _endMutation();
    }
  }

  void _clearPasswordsIfMounted() {
    if (mounted) {
      _clearPasswords();
    }
  }

  String _dateLabel(DateTime? date) {
    final strings = AppStrings.of(context);
    if (date == null) return strings.t('mobile.date_unavailable');

    String two(int value) => value.toString().padLeft(2, '0');

    return '${date.year}-${two(date.month)}-${two(date.day)}';
  }

  Widget _heading(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.green, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppTheme.forest,
            ),
          ),
        ),
      ],
    );
  }

  String _localizedAccountMessage(String message, String fallbackKey) {
    final strings = AppStrings.of(context);
    if (strings.language == 'en') return message;
    final localized = strings.authMessage(message);
    return localized != message ? localized : strings.t(fallbackKey);
  }

  Widget _notice(
    String message, {
    required bool error,
    required String fallbackKey,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: error ? const Color(0xFFFFEEEE) : const Color(0xFFE5F0E4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        _localizedAccountMessage(message, fallbackKey),
        style: TextStyle(
          color: error ? const Color(0xFF9B2424) : AppTheme.forest,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _summaryCard(AccountProfile profile) {
    final strings = AppStrings.of(context);
    final initial = String.fromCharCode(profile.fullName.trim().runes.first)
        .toUpperCase();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.forest, AppTheme.green],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: const Color(0xFFE5F0E4),
            child: Text(
              initial,
              style: const TextStyle(
                color: AppTheme.forest,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  profile.email,
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  strings.t('mobile.account_member_since', {
                    'date': _dateLabel(profile.createdAt),
                  }),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _personalCard(AccountProfile profile) {
    final strings = AppStrings.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(
              strings.t('mobile.account_personal'),
              Icons.person_outline,
            ),

            const SizedBox(height: 22),

            TextField(
              key: const ValueKey('profileName'),
              controller: _nameController,
              enabled: !_disabled,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: strings.t('mobile.full_name'),
                border: const OutlineInputBorder(),
                counterText: '',
              ),
            ),

            const SizedBox(height: 18),

            Text(
              strings.t('mobile.email'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 8),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF3EE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(profile.email),
            ),

            const SizedBox(height: 8),

            Text(
              strings.t('mobile.account_readonly'),
              style: const TextStyle(fontSize: 12),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('saveProfileName'),
                onPressed: _disabled ? null : _saveName,
                child: Text(
                  _mutating && !_changingPassword
                      ? strings.t('mobile.account_saving')
                      : strings.t('mobile.account_save'),
                ),
              ),
            ),

            if (_nameMessage != null)
              _notice(
                _nameMessage!,
                error: _nameError,
                fallbackKey: 'mobile.account_update_error',
              ),
          ],
        ),
      ),
    );
  }

  Widget _passwordField(
    TextEditingController controller,
    String label,
    String fieldKey,
  ) {
    final strings = AppStrings.of(context);
    final visible = _visiblePasswords.contains(fieldKey);
    final tooltipKey = switch (fieldKey) {
      'currentPassword' =>
        visible ? 'mobile.account_hide_current' : 'mobile.account_show_current',
      'newPassword' =>
        visible ? 'mobile.account_hide_new' : 'mobile.account_show_new',
      _ =>
        visible ? 'mobile.account_hide_confirm' : 'mobile.account_show_confirm',
    };

    final current = fieldKey == 'currentPassword';

    return TextField(
      key: ValueKey(fieldKey),
      controller: controller,
      enabled: !_disabled,
      obscureText: !visible,
      autofillHints: current
          ? const [AutofillHints.password]
          : const [AutofillHints.newPassword],
      enableSuggestions: false,
      autocorrect: false,
      maxLength: 128,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        counterText: '',
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: strings.t(tooltipKey),
          onPressed: _disabled
              ? null
              : () {
                  setState(() {
                    if (visible) {
                      _visiblePasswords.remove(fieldKey);
                    } else {
                      _visiblePasswords.add(fieldKey);
                    }
                  });
                },
          icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
        ),
      ),
    );
  }

  Widget _securityCard() {
    final strings = AppStrings.of(context);
    return AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(
                strings.t('mobile.account_security'),
                Icons.shield_outlined,
              ),

              const SizedBox(height: 22),

              _passwordField(
                _currentPassword,
                strings.t('mobile.account_current'),
                'currentPassword',
              ),

              const SizedBox(height: 16),

              _passwordField(
                _newPassword,
                strings.t('mobile.account_new'),
                'newPassword',
              ),

              const SizedBox(height: 16),

              _passwordField(
                _confirmPassword,
                strings.t('mobile.account_confirm_new'),
                'confirmNewPassword',
              ),

              const SizedBox(height: 14),

              PasswordLengthGuide(controller: _newPassword),

              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5EE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  strings.t('mobile.account_revocation'),
                  style: const TextStyle(fontSize: 13),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('changePassword'),
                  onPressed: _disabled ? null : _changePassword,
                  child: Text(
                    _changingPassword
                        ? strings.t('mobile.account_changing')
                        : strings.t('mobile.account_change'),
                  ),
                ),
              ),

              if (_passwordMessage != null)
                _notice(
                  _passwordMessage!,
                  error: true,
                  fallbackKey: 'mobile.account_password_error',
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoutCard() {
    final strings = AppStrings.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(strings.t('mobile.account_signout'), Icons.logout),

            const SizedBox(height: 12),

            Text(strings.t('mobile.account_signout_intro')),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('logout'),
                onPressed: _mutating || widget.busy
                    ? null
                    : () {
                        TextInput.finishAutofillContext(shouldSave: false);

                        _clearPasswords();
                        widget.onLogout();
                      },
                icon: const Icon(Icons.logout),
                label: Text(
                  widget.busy
                      ? strings.t('mobile.account_signing_out')
                      : strings.t('mobile.account_signout'),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF9B2424),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    if (!widget.api.isAuthenticated) {
      return Center(child: Text(strings.t('mobile.sign_in_again')));
    }

    final profile = _profile;

    return PopScope(
      canPop: !_mutating,
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              strings.t('mobile.account_title'),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),

            const SizedBox(height: 8),

            Text(strings.t('mobile.account_intro')),

            const SizedBox(height: 22),

            if (_loading)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_loadError != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        _localizedAccountMessage(
                          _loadError!,
                          'mobile.account_load_error',
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _load,
                        child: Text(strings.t('mobile.dashboard_retry')),
                      ),
                    ],
                  ),
                ),
              )
            else if (profile != null) ...[
              _summaryCard(profile),

              const SizedBox(height: 16),

              _personalCard(profile),

              const SizedBox(height: 16),

              _securityCard(),

              const SizedBox(height: 16),
            ],

            _logoutCard(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
