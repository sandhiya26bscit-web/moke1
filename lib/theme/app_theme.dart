import 'package:material_ui/material_ui.dart';

abstract final class AgreementColors {
  static const Color primary = Color(0xFF1D4E5F);
  static const Color primarySoft = Color(0xFFE4EFF2);
  static const Color accent = Color(0xFF2E7D6F);
  static const Color accentSoft = Color(0xFFE3F2EF);
  static const Color background = Color(0xFFF6F8F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A2830);
  static const Color textSecondary = Color(0xFF56666E);
  static const Color border = Color(0xFFD5E0E5);
  static const Color warningBg = Color(0xFFFFF5E6);
  static const Color warningText = Color(0xFF8A5300);
}

abstract final class AgreementTheme {
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AgreementColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AgreementColors.primarySoft,
      onPrimaryContainer: AgreementColors.textPrimary,
      secondary: AgreementColors.accent,
      onSecondary: Colors.white,
      secondaryContainer: AgreementColors.accentSoft,
      onSecondaryContainer: AgreementColors.textPrimary,
      surface: AgreementColors.surface,
      onSurface: AgreementColors.textPrimary,
      onSurfaceVariant: AgreementColors.textSecondary,
      outline: AgreementColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AgreementColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AgreementColors.surface,
        foregroundColor: AgreementColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: AgreementColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AgreementColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AgreementColors.border),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AgreementColors.primary,
        unselectedLabelColor: AgreementColors.textSecondary,
        indicatorColor: AgreementColors.primary,
        labelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        unselectedLabelStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AgreementColors.background,
        hintStyle: const TextStyle(color: AgreementColors.textSecondary, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AgreementColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AgreementColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AgreementColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
