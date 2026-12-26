import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/auth_controller.dart';
import 'state/nudge_controller.dart';
import 'theme/nudge_theme.dart';

void main() {
  runApp(const NudgeOutApp());
}

/// Root widget for NudgeOut.
class NudgeOutApp extends StatefulWidget {
  const NudgeOutApp({super.key, this.controller, this.authController});

  final NudgeController? controller;
  final AuthController? authController;

  @override
  State<NudgeOutApp> createState() => _NudgeOutAppState();
}

class _NudgeOutAppState extends State<NudgeOutApp> {
  late final NudgeController _controller;
  late final AuthController _authController;
  late final bool _ownsAuthController;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? NudgeController();
    if (!_controller.isInitialized) {
      _controller.initialize();
    }
    _ownsAuthController = widget.authController == null;
    _authController = widget.authController ?? AuthController();
    if (_authController.status == AuthStatus.loading) {
      _authController.initialize();
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    if (_ownsAuthController) {
      _authController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NudgeOut',
      debugShowCheckedModeBanner: false,
      theme: NudgeTheme.light,
      home: _AuthGate(controller: _controller, authController: _authController),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({required this.controller, required this.authController});

  final NudgeController controller;
  final AuthController authController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authController,
      builder: (context, _) {
        switch (authController.status) {
          case AuthStatus.loading:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.needsSetup:
          case AuthStatus.signedOut:
            return LoginScreen(controller: authController);
          case AuthStatus.signedIn:
            return HomeShell(
              controller: controller,
              biometricsAvailable: authController.biometricsAvailable,
              biometricEnabled: authController.biometricEnabled,
              onEnableBiometrics: () async {
                final enabled = await authController.enableBiometricUnlock();
                if (!context.mounted) return;
                final message = enabled
                    ? 'Fingerprint unlock enabled.'
                    : authController.errorMessage ??
                          'Fingerprint verification failed.';
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(message)));
              },
              onDisableBiometrics: () async {
                await authController.disableBiometricUnlock();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text('Fingerprint unlock disabled.'),
                    ),
                  );
              },
              onSignOut: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                authController.signOut();
              },
            );
        }
      },
    );
  }
}
