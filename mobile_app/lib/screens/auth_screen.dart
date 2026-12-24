import 'package:material_ui/material_ui.dart';

import '../services/api_client.dart';
import '../theme/app_theme.dart';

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
    _password.clear();
    _confirm.clear();
  }

  void _switchMode() {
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

        _clearPasswords();
        widget.onAuthenticated(user);
      }
    } on ApiException catch (error) {
      if (!mounted) return;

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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: ValueKey(id),
        controller: controller,
        enabled: !_busy,
        validator: validator,
        obscureText: secret && !_visible,
        autocorrect: !secret && !email,
        enableSuggestions: !secret,
        keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: toggle
              ? IconButton(
                  tooltip: _visible ? 'Hide password' : 'Show password',
                  onPressed: _busy
                      ? null
                      : () => setState(() => _visible = !_visible),
                  icon: Icon(
                    _visible ? Icons.visibility_off : Icons.visibility,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  const Text(
                    'Smarter farming. Healthier plants.',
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _register ? 'Create your account' : 'Welcome back',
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
                              label: 'Full name',
                              controller: _name,
                              icon: Icons.person_outline,
                              validator: (value) {
                                final name = value?.trim() ?? '';

                                return name.isEmpty || name.runes.length > 100
                                    ? 'Enter a valid full name'
                                    : null;
                              },
                            ),
                          _field(
                            id: 'email',
                            label: 'Email address',
                            controller: _email,
                            icon: Icons.email_outlined,
                            email: true,
                            validator: (value) {
                              final email = value?.trim() ?? '';

                              return !email.contains('@') || email.length > 255
                                  ? 'Enter a valid email'
                                  : null;
                            },
                          ),
                          _field(
                            id: 'password',
                            label: 'Password',
                            controller: _password,
                            icon: Icons.lock_outline,
                            secret: true,
                            toggle: true,
                            validator: (value) {
                              final length = (value ?? '').runes.length;

                              if (_register && (length < 15 || length > 128)) {
                                return 'Use 15 to 128 characters';
                              }

                              if (!_register && (length == 0 || length > 128)) {
                                return 'Enter your password';
                              }

                              return null;
                            },
                          ),
                          if (_register)
                            _field(
                              id: 'confirmPassword',
                              label: 'Confirm password',
                              controller: _confirm,
                              icon: Icons.lock_outline,
                              secret: true,
                              validator: (value) => value != _password.text
                                  ? 'Passwords do not match'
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
                                    _register ? 'Create account' : 'Sign in',
                                  ),
                          ),
                          if (_message != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              _message!,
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
                                  ? 'Already have an account? Sign in'
                                  : 'New to AgroCare AI? Register',
                            ),
                          ),
                        ],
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
