import 'package:material_ui/material_ui.dart';

/// Core Liquid Glass visual palette and Material 3 theme for HAIBUL AI.
abstract final class HaibulColors {
  static const Color spaceBlack = Color(0xFF03050C);
  static const Color deepSpace = Color(0xFF050A18);
  static const Color midnightNavy = Color(0xFF0B1430);
  static const Color nebulaIndigo = Color(0xFF131C46);

  static const Color electricBlue = Color(0xFF2F80FF);
  static const Color brightAzure = Color(0xFF38BDF8);
  static const Color iceBlue = Color(0xFF9BE7FF);
  static const Color frostWhite = Color(0xFFF4F8FF);
  static const Color mutedIce = Color(0xFF9CB2D4);
  static const Color dimIce = Color(0xFF6B80A3);

  static const Color violet = Color(0xFF8B5CF6);
  static const Color softPurple = Color(0xFFB388FF);
  static const Color cyan = Color(0xFF22D3EE);

  static const Color crimson = Color(0xFFEF4444);
  static const Color darkCrimson = Color(0xFF7F1D1D);
  static const Color coralGlow = Color(0xFFFB7185);

  static const Color statusOnline = Color(0xFF34D399);
  static const Color statusStandby = Color(0xFFFBBF24);

  static const Color glassFillTop = Color(0x24FFFFFF);
  static const Color glassFillBottom = Color(0x0A9BE7FF);
  static const Color glassBorderBright = Color(0x52FFFFFF);
  static const Color glassBorderSubtle = Color(0x18FFFFFF);
}

abstract final class HaibulTheme {
  static ThemeData build() {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: HaibulColors.electricBlue,
      onPrimary: HaibulColors.frostWhite,
      secondary: HaibulColors.violet,
      onSecondary: HaibulColors.frostWhite,
      tertiary: HaibulColors.cyan,
      surface: HaibulColors.deepSpace,
      onSurface: HaibulColors.frostWhite,
      onSurfaceVariant: HaibulColors.mutedIce,
      error: HaibulColors.crimson,
      outline: HaibulColors.glassBorderSubtle,
    );

    final baseText = Typography.whiteMountainView;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Roboto',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: HaibulColors.spaceBlack,
      canvasColor: HaibulColors.spaceBlack,
      splashColor: HaibulColors.electricBlue.withValues(alpha: 0.14),
      highlightColor: HaibulColors.iceBlue.withValues(alpha: 0.06),
      textTheme: baseText.copyWith(
        displaySmall: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.9,
          height: 1.12,
          color: HaibulColors.frostWhite,
        ),
        headlineMedium: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          height: 1.18,
          color: HaibulColors.frostWhite,
        ),
        headlineSmall: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: HaibulColors.frostWhite,
        ),
        titleLarge: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: HaibulColors.frostWhite,
        ),
        titleMedium: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: HaibulColors.frostWhite,
        ),
        bodyLarge: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          height: 1.45,
          color: HaibulColors.frostWhite,
        ),
        bodyMedium: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          height: 1.4,
          color: HaibulColors.mutedIce,
        ),
        labelLarge: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: HaibulColors.frostWhite,
        ),
        labelSmall: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.1,
          color: HaibulColors.iceBlue,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      iconTheme: const IconThemeData(
        color: HaibulColors.frostWhite,
        size: 22,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: InputBorder.none,
        hintStyle: TextStyle(
          color: HaibulColors.mutedIce.withValues(alpha: 0.62),
          fontSize: 14.5,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: HaibulColors.midnightNavy.withValues(alpha: 0.92),
        contentTextStyle: const TextStyle(
          color: HaibulColors.frostWhite,
          fontSize: 13,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: HaibulColors.iceBlue.withValues(alpha: 0.25),
          ),
        ),
      ),
    );
  }
}
