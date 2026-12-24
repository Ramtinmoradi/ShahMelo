import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const fontFamily = 'DMSans';
  static const fallbackFontFamily = 'Vazirmatn';

  static TextTheme textTheme(Color color) => TextTheme(
    displayLarge: _style(30, 700, 36, color, -0.5),
    headlineLarge: _style(24, 700, 30, color, -0.3),
    titleLarge: _style(18, 600, 24, color, -0.2),
    titleMedium: _style(16, 600, 22, color),
    bodyMedium: _style(14, 500, 20, color),
    bodyLarge: _style(14, 400, 20, color),
    labelLarge: _style(12, 500, 16, color),
    labelSmall: _style(12, 400, 14, color),
  );

  static TextStyle _style(
    double size,
    int weight,
    double height,
    Color color, [
    double? letterSpacing,
  ]) {
    return TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: const [fallbackFontFamily],
      fontSize: size,
      fontWeight: FontWeight.values[weight ~/ 100 - 1],
      height: height / size,
      letterSpacing: letterSpacing,
      color: color,
    );
  }
}
