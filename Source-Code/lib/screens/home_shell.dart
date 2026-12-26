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
  });

  final NudgeController controller;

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
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: pages[_selectedIndex],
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
                selectedIcon: Icon(Icons.today_rounded, color: NudgeTheme.ember),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_outlined),
                selectedIcon: Icon(Icons.history_rounded, color: NudgeTheme.ember),
                label: 'Log',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded, color: NudgeTheme.ember),
                label: 'Momentum',
              ),
            ],
          ),
        );
      },
    );
  }
}
