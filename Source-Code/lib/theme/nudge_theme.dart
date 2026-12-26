import 'package:material_ui/material_ui.dart';

/// Warm, calm, high-contrast theme for NudgeOut.
class NudgeTheme {
  static const Color canvas = Color(0xFFF7F5F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF181C24);
  static const Color mutedInk = Color(0xFF5F6673);
  static const Color border = Color(0xFFE5E1D8);

  static const Color ember = Color(0xFFD95D39);
  static const Color emberSoft = Color(0xFFFBEAE4);
  static const Color sage = Color(0xFF2D6A4F);
  static const Color sageSoft = Color(0xFFE7F2EC);
  static const Color ochre = Color(0xFFB5651D);
  static const Color ochreSoft = Color(0xFFFAF0E4);

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ember,
        primary: ember,
        surface: surface,
        onSurface: ink,
      ),
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: emberSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? ink : mutedInk,
          );
        }),
      ),
    );
  }
}
