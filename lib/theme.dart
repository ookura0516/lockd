import 'package:flutter/material.dart';

/// LOCKD のダークな脱出ゲーム調テーマ。near-black + 鍵の金色。
class LockdTheme {
  static const Color bg = Color(0xFF15131C); // near-black indigo
  static const Color surface = Color(0xFF211E2B);
  static const Color surfaceHi = Color(0xFF2C2838);
  static const Color gold = Color(0xFFC9A24B); // lock & key gold
  static const Color goldBright = Color(0xFFE8C56B);
  static const Color textDim = Color(0xFF9A93A8);
  static const Color danger = Color(0xFFCF6679);
  static const Color good = Color(0xFF6BCB8B);

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: gold,
        onPrimary: Color(0xFF1A1610),
        secondary: goldBright,
        surface: surface,
        onSurface: Color(0xFFEDE9F2),
        error: danger,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        foregroundColor: gold,
        elevation: 0,
        centerTitle: true,
      ),
      cardColor: surface,
      dialogTheme: const DialogThemeData(backgroundColor: surface),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceHi,
        contentTextStyle: TextStyle(color: Color(0xFFEDE9F2)),
        behavior: SnackBarBehavior.floating,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: const Color(0xFF1A1610),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  static const BoxDecoration roomGradient = BoxDecoration(
    gradient: RadialGradient(
      center: Alignment(0, -0.2),
      radius: 1.1,
      colors: [Color(0xFF2A2438), Color(0xFF15131C), Color(0xFF0C0A12)],
      stops: [0.0, 0.6, 1.0],
    ),
  );
}
