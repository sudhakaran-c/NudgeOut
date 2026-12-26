import 'package:material_ui/material_ui.dart';
import 'screens/home_shell.dart';
import 'state/nudge_controller.dart';
import 'theme/nudge_theme.dart';

void main() {
  runApp(const NudgeOutApp());
}

/// Root widget for NudgeOut.
class NudgeOutApp extends StatefulWidget {
  const NudgeOutApp({super.key, this.controller});

  final NudgeController? controller;

  @override
  State<NudgeOutApp> createState() => _NudgeOutAppState();
}

class _NudgeOutAppState extends State<NudgeOutApp> {
  late final NudgeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? NudgeController();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NudgeOut',
      debugShowCheckedModeBanner: false,
      theme: NudgeTheme.light,
      home: HomeShell(controller: _controller),
    );
  }
}
