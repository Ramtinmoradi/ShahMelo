import 'package:flutter/material.dart';

import '../typography/app_typography.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData light() => _theme(
    brightness: Brightness.light,
    background: AppColors.backgroundLight,
    surface: AppColors.surfaceLight,
    text: AppColors.textLight,
    secondary: AppColors.secondaryLight,
    divider: AppColors.dividerLight,
  );

  static ThemeData dark() => _theme(
    brightness: Brightness.dark,
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    text: AppColors.textDark,
    secondary: AppColors.secondaryDark,
    divider: AppColors.dividerDark,
  );

  static ThemeData _theme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color text,
    required Color secondary,
    required Color divider,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: text,
      onPrimary: background,
      secondary: surface,
      onSecondary: text,
      error: text,
      onError: background,
      surface: surface,
      onSurface: text,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      dividerColor: divider,
      textTheme: AppTypography.textTheme(text),
      iconTheme: IconThemeData(color: text),
      splashFactory: NoSplash.splashFactory,
      useMaterial3: true,
    );
  }
}
