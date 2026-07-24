import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const _background = Color(0xFF101114);
  static const _surface = Color(0xFF191B20);
  static const _primary = Color(0xFFE8E1D5);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: Brightness.dark,
      surface: _surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _background,
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 4),
      ),
    );
  }
}
