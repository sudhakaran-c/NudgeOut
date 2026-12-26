import 'package:material_ui/material_ui.dart';

import '../state/auth_controller.dart';
import '../theme/nudge_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.controller});

  final AuthController controller;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (widget.controller.status == AuthStatus.needsSetup) {
      await widget.controller.createAccount(
        username: _usernameController.text,
        password: _passwordController.text,
      );
    } else {
      await widget.controller.signIn(
        username: _usernameController.text,
        password: _passwordController.text,
      );
    }
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: NudgeTheme.canvas,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: NudgeTheme.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: NudgeTheme.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: NudgeTheme.ember, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isSetup = widget.controller.status == AuthStatus.needsSetup;
        final busy = widget.controller.isBusy;
        final error = widget.controller.errorMessage;

        return Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF9FAFB), Color(0xFFE5E8ED)],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: NudgeTheme.emberSoft,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.lock_outline_rounded,
                                  color: NudgeTheme.ember,
                                  size: 26,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              isSetup ? 'Create local account' : 'Welcome back',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: NudgeTheme.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isSetup
                                  ? 'Set a username and password to protect NudgeOut on this device. No email needed.'
                                  : 'Enter your username and password to unlock your daily actions.',
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: NudgeTheme.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 22),
                            TextField(
                              key: const Key('username_field'),
                              controller: _usernameController,
                              enabled: !busy,
                              autocorrect: false,
                              enableSuggestions: false,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.username],
                              decoration: _fieldDecoration(
                                label: 'Username',
                                icon: Icons.person_outline_rounded,
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              key: const Key('password_field'),
                              controller: _passwordController,
                              enabled: !busy,
                              obscureText: _obscurePassword,
                              autocorrect: false,
                              enableSuggestions: false,
                              textInputAction: TextInputAction.done,
                              autofillHints: isSetup
                                  ? const [AutofillHints.newPassword]
                                  : const [AutofillHints.password],
                              onSubmitted: (_) {
                                if (!busy) {
                                  _submit();
                                }
                              },
                              decoration: _fieldDecoration(
                                label: 'Password',
                                icon: Icons.lock_outline_rounded,
                                suffixIcon: IconButton(
                                  key: const Key('toggle_password_visibility'),
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: busy
                                      ? null
                                      : () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),
                            if (error != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                key: const Key('auth_error'),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: NudgeTheme.emberSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      color: NudgeTheme.ember,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        error,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          height: 1.35,
                                          fontWeight: FontWeight.w600,
                                          color: NudgeTheme.ink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 50,
                              child: FilledButton(
                                key: const Key('auth_submit_button'),
                                onPressed: busy ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: NudgeTheme.ember,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: NudgeTheme.ember
                                      .withValues(alpha: 0.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: busy
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        isSetup
                                            ? 'Create Account'
                                            : 'Unlock NudgeOut',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                            if (!isSetup &&
                                widget.controller.biometricEnabled) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 50,
                                child: OutlinedButton.icon(
                                  key: const Key('biometric_unlock_button'),
                                  onPressed: busy
                                      ? null
                                      : () => widget.controller
                                            .unlockWithBiometrics(),
                                  icon: const Icon(Icons.fingerprint_rounded),
                                  label: const Text('Unlock with fingerprint'),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Text(
                              isSetup
                                  ? 'Your account is stored only on this device.'
                                  : 'Local-only lock. There is no email recovery.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: NudgeTheme.mutedInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
