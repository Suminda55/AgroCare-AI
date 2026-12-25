import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show AutofillHints, TextInput;

import '../l10n/app_strings.dart';
import '../widgets/language_selector.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/password_length_guide.dart';

class AuthScreen extends StatefulWidget {
  final ApiClient api;
  final ValueChanged<Map<String, dynamic>> onAuthenticated;
  final String? initialMessage;

  const AuthScreen({
    super.key,
    required this.api,
    required this.onAuthenticated,
    this.initialMessage,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _register = false;
  bool _visible = false;
  bool _confirmVisible = false;
  bool _busy = false;
  bool _error = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _message = widget.initialMessage;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _clearPasswords() {
    _visible = false;
    _confirmVisible = false;

    _password.clear();
    _confirm.clear();
  }

  void _switchMode() {
    FocusScope.of(context).unfocus();

    TextInput.finishAutofillContext(shouldSave: false);

    setState(() {
      _register = !_register;
      _visible = false;
      _message = null;
      _clearPasswords();
    });
  }

  Future<void> _submit() async {
    if (_busy || _form.currentState?.validate() != true) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _busy = true;
      _visible = false;
      _confirmVisible = false;
      _message = null;
      _error = false;
    });

    try {
      if (_register) {
        await widget.api.register(
          fullName: _name.text,
          email: _email.text,
          password: _password.text,
        );

        if (!mounted) return;

        TextInput.finishAutofillContext(shouldSave: true);

        setState(() {
          _register = false;
          _visible = false;
          _clearPasswords();
          _message = 'Account created. Please sign in.';
        });
      } else {
        final user = await widget.api.login(
          email: _email.text,
          password: _password.text,
        );

        if (!mounted) return;

        TextInput.finishAutofillContext(shouldSave: true);

        _clearPasswords();
        widget.onAuthenticated(user);
      }
    } on ApiException catch (error) {
      if (!mounted) return;

      TextInput.finishAutofillContext(shouldSave: false);

      setState(() {
        _error = true;
        _message = error.message;
        _clearPasswords();
      });
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Widget _field({
    required String id,
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String? Function(String?) validator,
    bool secret = false,
    bool email = false,
    bool toggle = false,
    Iterable<String>? autofillHints,
  }) {
    final strings = AppStrings.of(context);
    final isConfirmation = id == 'confirmPassword';

    final visible = isConfirmation ? _confirmVisible : _visible;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: ValueKey(id),
        controller: controller,
        enabled: !_busy,
        validator: validator,
        obscureText: secret && !visible,
        autofillHints: autofillHints,
        autocorrect: !secret && !email,
        enableSuggestions: !secret,
        keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: toggle
              ? IconButton(
                  tooltip: strings.t(
                    isConfirmation
                        ? (visible
                              ? 'mobile.hide_confirm'
                              : 'mobile.show_confirm')
                        : (visible
                              ? 'mobile.hide_password'
                              : 'mobile.show_password'),
                  ),
                  onPressed: _busy
                      ? null
                      : () {
                          setState(() {
                            if (isConfirmation) {
                              _confirmVisible = !_confirmVisible;
                            } else {
                              _visible = !_visible;
                            }
                          });
                        },
                  icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (AppLanguageScope.maybeOf(context) != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: LanguageMenuButton(enabled: !_busy),
                    ),
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.forest,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: Colors.white,
                        size: 46,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'AgroCare AI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.forest,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.t('mobile.tagline'),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFDCE8DC)),
                    ),
                    child: Form(
                      key: _form,
                      child: AutofillGroup(
                        onDisposeAction: AutofillContextAction.cancel,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _register
                                  ? strings.t('mobile.create_title')
                                  : strings.t('mobile.welcome'),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.forest,
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (_register)
                              _field(
                                id: 'fullName',
                                label: strings.t('mobile.full_name'),
                                controller: _name,
                                icon: Icons.person_outline,
                                validator: (value) {
                                  final name = value?.trim() ?? '';

                                  return name.isEmpty || name.runes.length > 100
                                      ? strings.t('mobile.invalid_name')
                                      : null;
                                },
                              ),
                            _field(
                              id: 'email',
                              label: strings.t('mobile.email'),
                              controller: _email,
                              icon: Icons.email_outlined,
                              email: true,
                              autofillHints: _register
                                  ? const [
                                      AutofillHints.newUsername,
                                      AutofillHints.email,
                                    ]
                                  : const [
                                      AutofillHints.username,
                                      AutofillHints.email,
                                    ],
                              validator: (value) {
                                final email = value?.trim() ?? '';

                                return !email.contains('@') ||
                                        email.length > 255
                                    ? strings.t('mobile.invalid_email')
                                    : null;
                              },
                            ),
                            _field(
                              id: 'password',
                              label: strings.t('mobile.password'),
                              controller: _password,
                              icon: Icons.lock_outline,
                              secret: true,
                              toggle: true,
                              autofillHints: _register
                                  ? const [AutofillHints.newPassword]
                                  : const [AutofillHints.password],
                              validator: (value) {
                                final length = (value ?? '').runes.length;

                                if (_register &&
                                    (length < 15 || length > 128)) {
                                  return strings.t('mobile.password_policy');
                                }

                                if (!_register &&
                                    (length == 0 || length > 128)) {
                                  return strings.t('mobile.enter_password');
                                }

                                return null;
                              },
                            ),
                            if (_register) ...[
                              PasswordLengthGuide(controller: _password),
                              const SizedBox(height: 16),
                            ],
                            if (_register)
                              _field(
                                id: 'confirmPassword',
                                label: strings.t('mobile.confirm'),
                                controller: _confirm,
                                icon: Icons.lock_outline,
                                secret: true,
                                toggle: true,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                validator: (value) => value != _password.text
                                    ? strings.t('mobile.mismatch')
                                    : null,
                              ),
                            FilledButton(
                              key: const ValueKey('authSubmit'),
                              onPressed: _busy ? null : _submit,
                              child: _busy
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      _register
                                          ? strings.t('mobile.create')
                                          : strings.t('mobile.sign_in'),
                                    ),
                            ),
                            if (_message != null) ...[
                              const SizedBox(height: 14),
                              Text(
                                strings.authMessage(_message!),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _error
                                      ? Colors.red.shade700
                                      : AppTheme.green,
                                ),
                              ),
                            ],
                            TextButton(
                              key: const ValueKey('switchMode'),
                              onPressed: _busy ? null : _switchMode,
                              child: Text(
                                _register
                                    ? strings.t('mobile.has_account')
                                    : strings.t('mobile.new_account'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
