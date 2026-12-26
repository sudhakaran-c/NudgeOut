import 'package:material_ui/material_ui.dart';

import '../state/nudge_controller.dart';
import '../theme/nudge_theme.dart';
import 'history_screen.dart';
import 'momentum_screen.dart';
import 'today_screen.dart';

/// Root navigation shell with 3 focused tabs: Today, Log, Momentum.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
    this.onSignOut,
    this.biometricsAvailable = false,
    this.biometricEnabled = false,
    this.onEnableBiometrics,
    this.onDisableBiometrics,
  });

  final NudgeController controller;
  final VoidCallback? onSignOut;
  final bool biometricsAvailable;
  final bool biometricEnabled;
  final VoidCallback? onEnableBiometrics;
  final VoidCallback? onDisableBiometrics;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final pages = [
          TodayScreen(controller: widget.controller),
          HistoryScreen(controller: widget.controller),
          MomentumScreen(controller: widget.controller),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(
                  Icons.north_east_rounded,
                  color: NudgeTheme.ember,
                  size: 22,
                ),
                SizedBox(width: 8),
                Text('NudgeOut'),
              ],
            ),
            actions: [
              if (widget.biometricsAvailable)
                IconButton(
                  key: const Key('biometric_toggle_button'),
                  tooltip: widget.biometricEnabled
                      ? 'Disable fingerprint unlock'
                      : 'Enable fingerprint unlock',
                  onPressed: widget.biometricEnabled
                      ? widget.onDisableBiometrics
                      : widget.onEnableBiometrics,
                  icon: Icon(
                    widget.biometricEnabled
                        ? Icons.fingerprint_rounded
                        : Icons.fingerprint,
                  ),
                ),
              if (widget.onSignOut != null)
                IconButton(
                  key: const Key('sign_out_button'),
                  tooltip: 'Lock app',
                  onPressed: widget.onSignOut,
                  icon: const Icon(Icons.lock_outline_rounded),
                ),
            ],
          ),
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [NudgeTheme.canvas, Color(0xFFE9ECF0)],
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: pages[_selectedIndex],
              ),
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(
                  Icons.today_rounded,
                  color: NudgeTheme.ember,
                ),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_outlined),
                selectedIcon: Icon(
                  Icons.history_rounded,
                  color: NudgeTheme.ember,
                ),
                label: 'Log',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(
                  Icons.insights_rounded,
                  color: NudgeTheme.ember,
                ),
                label: 'Momentum',
              ),
            ],
          ),
        );
      },
    );
  }
}
