import 'package:material_ui/material_ui.dart';

class CourtColors {
  const CourtColors._();

  // Championship Night Court Palette — high contrast outdoors & under floodlights
  static const Color background = Color(0xFF08120F);
  static const Color surface = Color(0xFF101F1A);
  static const Color surfaceElevated = Color(0xFF162A23);
  static const Color surfaceBright = Color(0xFF1E372E);
  static const Color border = Color(0xFF264439);

  // Tennis Ball Optic Volt (Primary / Player 1 / Server)
  static const Color volt = Color(0xFFD4FF2A);
  static const Color voltDim = Color(0xFF2B3810);

  // Roland-Garros Clay Terracotta (Alerts / Deciding Point / Player 2)
  static const Color clay = Color(0xFFFF7A3D);
  static const Color clayDim = Color(0xFF3A1D12);

  // Hard Court Blue (Tie-break / Secondary highlight)
  static const Color hardCourtBlue = Color(0xFF38BDF8);
  static const Color hardCourtBlueDim = Color(0xFF102A38);

  // Championship Emerald & Gold
  static const Color emerald = Color(0xFF22C55E);
  static const Color gold = Color(0xFFFACC15);

  // Typography
  static const Color textPrimary = Color(0xFFF6FAF7);
  static const Color textSecondary = Color(0xFF9EB5AA);
  static const Color textMuted = Color(0xFF6B8478);

  static const Color danger = Color(0xFFEF4444);
}

class AppTheme {
  const AppTheme._();

  static ThemeData darkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: CourtColors.volt,
      onPrimary: Color(0xFF0A1404),
      secondary: CourtColors.clay,
      onSecondary: Color(0xFF1B0903),
      tertiary: CourtColors.hardCourtBlue,
      surface: CourtColors.surface,
      onSurface: CourtColors.textPrimary,
      error: CourtColors.danger,
      onError: Colors.white,
      outline: CourtColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CourtColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: CourtColors.background,
        foregroundColor: CourtColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: CourtColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: CourtColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: CourtColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CourtColors.surfaceElevated,
        hintStyle: const TextStyle(color: CourtColors.textMuted),
        labelStyle: const TextStyle(color: CourtColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: CourtColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: CourtColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: CourtColors.volt, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CourtColors.volt,
          foregroundColor: const Color(0xFF0A1404),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CourtColors.textPrimary,
          side: const BorderSide(color: CourtColors.border, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CourtColors.surfaceBright,
        contentTextStyle: const TextStyle(
          color: CourtColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: CourtColors.surface,
        selectedItemColor: CourtColors.volt,
        unselectedItemColor: CourtColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerColor: CourtColors.border,
    );
  }
}
