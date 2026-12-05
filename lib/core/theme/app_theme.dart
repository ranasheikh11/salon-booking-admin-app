import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData dark({bool useGoogleFonts = true}) {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = useGoogleFonts
        ? GoogleFonts.hindSiliguriTextTheme(base.textTheme)
        : base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        onPrimary: AppColors.accentInk,
        secondary: AppColors.accentHover,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        error: AppColors.dangerText,
      ),
      textTheme: textTheme
          .copyWith(
            titleLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            titleMedium: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            titleSmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            bodyLarge: const TextStyle(fontSize: 13),
            bodyMedium: const TextStyle(fontSize: 12),
            bodySmall: const TextStyle(fontSize: 11),
          )
          .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.muted,
        selectedLabelStyle: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 10),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: AppColors.card,
        dialBackgroundColor: AppColors.surface,
        dialHandColor: AppColors.accent,
        dialTextColor: AppColors.ink,
        hourMinuteColor: AppColors.surface,
        hourMinuteTextColor: AppColors.ink,
        dayPeriodColor: AppColors.accent,
        dayPeriodTextColor: AppColors.ink,
        entryModeIconColor: AppColors.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.border)),
      ),
      dividerColor: AppColors.border,
    );
  }
}
