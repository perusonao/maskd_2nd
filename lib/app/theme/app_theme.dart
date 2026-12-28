import 'package:flutter/material.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';

abstract final class AppTheme {
  /// 同梱フォント。欧文は既定のまま、日本語だけこれで描く。
  static const japaneseFontFallback = ['MaskdSansJP'];

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      brightness: Brightness.dark,
      surface: AppColors.surfaceRaised,
      primary: AppColors.gold,
      onPrimary: AppColors.background,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamilyFallback: japaneseFontFallback,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      splashColor: AppColors.gold.withValues(alpha: .12),
      highlightColor: AppColors.gold.withValues(alpha: .06),
      dividerColor: AppColors.goldDark,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundColor: AppColors.background,
          backgroundColor: AppColors.gold,
          shape: const BeveledRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(3)),
          ),
          minimumSize: const Size(48, 44),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ivory,
          side: const BorderSide(color: AppColors.goldDark),
          shape: const BeveledRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(3)),
          ),
          minimumSize: const Size(48, 44),
        ),
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: AppColors.goldBright,
          fontFamily: 'serif',
          fontWeight: FontWeight.w600,
          letterSpacing: 5,
        ),
        titleLarge: TextStyle(
          color: AppColors.ivory,
          fontFamily: 'serif',
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
        titleMedium: TextStyle(
          color: AppColors.ivory,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(color: AppColors.ivory, height: 1.35),
        bodySmall: TextStyle(color: AppColors.textMuted, height: 1.3),
        labelLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: .6),
        labelSmall: TextStyle(color: AppColors.textMuted),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.surfaceRaised,
        contentTextStyle: TextStyle(
          color: AppColors.ivory,
          fontFamilyFallback: japaneseFontFallback,
        ),
        shape: Border(top: BorderSide(color: AppColors.goldDark)),
      ),
    );
  }
}
