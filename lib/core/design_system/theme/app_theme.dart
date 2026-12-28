import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light => _buildTheme(
    brightness: Brightness.light,
    palette: ShahmeloThemeExtension.light,
  );

  static ThemeData get dark => _buildTheme(
    brightness: Brightness.dark,
    palette: ShahmeloThemeExtension.dark,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ShahmeloThemeExtension palette,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      secondary: palette.accentCoral,
      onSecondary: Colors.white,
      error: palette.accentCoral,
      onError: Colors.white,
      tertiary: palette.accentSand,
      onTertiary: palette.textPrimary,
      surface: palette.surface,
      onSurface: palette.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      dividerColor: palette.divider,
      dividerTheme: DividerThemeData(
        color: palette.divider,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: palette.textPrimary,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: palette.surface,
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge.copyWith(
          color: palette.textPrimary,
        ),
        headlineLarge: AppTypography.headlineLarge.copyWith(
          color: palette.textPrimary,
        ),
        titleLarge: AppTypography.titleLarge.copyWith(
          color: palette.textPrimary,
        ),
        titleMedium: AppTypography.titleMedium.copyWith(
          color: palette.textPrimary,
        ),
        bodyMedium: AppTypography.bodyMedium.copyWith(
          color: palette.textPrimary,
        ),
        bodyLarge: AppTypography.bodyRegular.copyWith(
          color: palette.textPrimary,
        ),
        labelMedium: AppTypography.labelMedium.copyWith(
          color: palette.textSecondary,
        ),
        bodySmall: AppTypography.captionRegular.copyWith(
          color: palette.textSecondary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceSubtle,
        border: const OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.smRadius,
          borderSide: BorderSide.none,
        ),
        hintStyle: AppTypography.bodyRegular.copyWith(
          color: palette.textTertiary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surfaceElevated,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.lg),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.accentCoral,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: Colors.white,
        ),
        actionTextColor: Colors.white,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
      ),
      extensions: [palette],
    );
  }
}
