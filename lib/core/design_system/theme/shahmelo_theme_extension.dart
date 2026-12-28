import 'package:material_ui/material_ui.dart';
import 'package:shahmelo/core/design_system/colors/app_colors.dart';

@immutable
class ShahmeloThemeExtension extends ThemeExtension<ShahmeloThemeExtension> {
  const ShahmeloThemeExtension({
    required this.background, required this.surface, required this.surfaceElevated,
    required this.surfaceSubtle, required this.surfaceSecondary, required this.primary,
    required this.onPrimary, required this.brandTealSoft, required this.brandTealMist,
    required this.accentCoral, required this.accentSand, required this.textPrimary,
    required this.textSecondary, required this.textTertiary, required this.iconPrimary,
    required this.iconSecondary, required this.divider, required this.borderStrong,
    required this.progressActive, required this.progressTrack, required this.navSelected,
    required this.navUnselected,
  });

  final Color background, surface, surfaceElevated, surfaceSubtle, surfaceSecondary;
  final Color primary, onPrimary, brandTealSoft, brandTealMist, accentCoral, accentSand;
  final Color textPrimary, textSecondary, textTertiary, iconPrimary, iconSecondary;
  final Color divider, borderStrong, progressActive, progressTrack, navSelected, navUnselected;

  static const light = ShahmeloThemeExtension(
    background: AppColors.lightBackground, surface: AppColors.lightSurface,
    surfaceElevated: AppColors.lightSurfaceElevated, surfaceSubtle: AppColors.lightSurfaceSubtle,
    surfaceSecondary: AppColors.lightSurfaceSecondary, primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary, brandTealSoft: AppColors.brandTealSoft,
    brandTealMist: AppColors.brandTealMist, accentCoral: AppColors.brandCoral,
    accentSand: AppColors.brandSand, textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary, textTertiary: AppColors.lightTextTertiary,
    iconPrimary: AppColors.lightIconPrimary, iconSecondary: AppColors.lightIconSecondary,
    divider: AppColors.lightDivider, borderStrong: AppColors.lightBorderStrong,
    progressActive: AppColors.lightProgressActive, progressTrack: AppColors.lightProgressTrack,
    navSelected: AppColors.lightNavSelected, navUnselected: AppColors.lightNavUnselected,
  );

  static const dark = ShahmeloThemeExtension(
    background: AppColors.darkBackground, surface: AppColors.darkSurface,
    surfaceElevated: AppColors.darkSurfaceElevated, surfaceSubtle: AppColors.darkSurfaceSubtle,
    surfaceSecondary: AppColors.darkSurfaceSecondary, primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary, brandTealSoft: AppColors.brandTealSoft,
    brandTealMist: AppColors.brandTealMist, accentCoral: AppColors.brandCoral,
    accentSand: AppColors.brandSand, textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary, textTertiary: AppColors.darkTextTertiary,
    iconPrimary: AppColors.darkIconPrimary, iconSecondary: AppColors.darkIconSecondary,
    divider: AppColors.darkDivider, borderStrong: AppColors.darkBorderStrong,
    progressActive: AppColors.darkProgressActive, progressTrack: AppColors.darkProgressTrack,
    navSelected: AppColors.darkNavSelected, navUnselected: AppColors.darkNavUnselected,
  );

  @override
  ShahmeloThemeExtension copyWith({
    Color? background, Color? surface, Color? surfaceElevated, Color? surfaceSubtle,
    Color? surfaceSecondary, Color? primary, Color? onPrimary, Color? brandTealSoft,
    Color? brandTealMist, Color? accentCoral, Color? accentSand, Color? textPrimary,
    Color? textSecondary, Color? textTertiary, Color? iconPrimary, Color? iconSecondary,
    Color? divider, Color? borderStrong, Color? progressActive, Color? progressTrack,
    Color? navSelected, Color? navUnselected,
  }) => ShahmeloThemeExtension(
    background: background ?? this.background, surface: surface ?? this.surface,
    surfaceElevated: surfaceElevated ?? this.surfaceElevated,
    surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
    surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
    primary: primary ?? this.primary, onPrimary: onPrimary ?? this.onPrimary,
    brandTealSoft: brandTealSoft ?? this.brandTealSoft,
    brandTealMist: brandTealMist ?? this.brandTealMist,
    accentCoral: accentCoral ?? this.accentCoral, accentSand: accentSand ?? this.accentSand,
    textPrimary: textPrimary ?? this.textPrimary, textSecondary: textSecondary ?? this.textSecondary,
    textTertiary: textTertiary ?? this.textTertiary, iconPrimary: iconPrimary ?? this.iconPrimary,
    iconSecondary: iconSecondary ?? this.iconSecondary, divider: divider ?? this.divider,
    borderStrong: borderStrong ?? this.borderStrong, progressActive: progressActive ?? this.progressActive,
    progressTrack: progressTrack ?? this.progressTrack, navSelected: navSelected ?? this.navSelected,
    navUnselected: navUnselected ?? this.navUnselected,
  );

  @override
  ShahmeloThemeExtension lerp(covariant ShahmeloThemeExtension? other, double t) {
    if (other == null) return this;
    return ShahmeloThemeExtension(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceSecondary: Color.lerp(surfaceSecondary, other.surfaceSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      brandTealSoft: Color.lerp(brandTealSoft, other.brandTealSoft, t)!,
      brandTealMist: Color.lerp(brandTealMist, other.brandTealMist, t)!,
      accentCoral: Color.lerp(accentCoral, other.accentCoral, t)!,
      accentSand: Color.lerp(accentSand, other.accentSand, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      progressActive: Color.lerp(progressActive, other.progressActive, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      navSelected: Color.lerp(navSelected, other.navSelected, t)!,
      navUnselected: Color.lerp(navUnselected, other.navUnselected, t)!,
    );
  }
}

extension ShahmeloThemeContext on BuildContext {
  ShahmeloThemeExtension get shahmeloColors =>
      Theme.of(this).extension<ShahmeloThemeExtension>() ?? ShahmeloThemeExtension.light;
}
