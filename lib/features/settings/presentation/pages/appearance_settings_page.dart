import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/core/design_system/colors/app_colors.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/features/settings/presentation/bloc/settings_cubit.dart';

class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final settings = context.watch<SettingsCubit>().state;
    final followSystem = settings.themeMode == ThemeMode.system;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Appearance'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s20),
        children: [
          Text(
            'THEME MODE',
            style: AppTypography.labelMedium.copyWith(
              color: colors.textSecondary,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: _ThemePreviewCard(
                  label: 'Light',
                  selected: settings.themeMode == ThemeMode.light,
                  previewBg: AppColors.lightBackground,
                  previewSurface: AppColors.lightSurface,
                  previewAccent: AppColors.lightPrimary,
                  onTap: () => context.read<SettingsCubit>().setThemeMode(
                    ThemeMode.light,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _ThemePreviewCard(
                  label: 'Dark',
                  selected: settings.themeMode == ThemeMode.dark,
                  previewBg: AppColors.darkBackground,
                  previewSurface: AppColors.darkSurface,
                  previewAccent: AppColors.darkPrimary,
                  onTap: () => context.read<SettingsCubit>().setThemeMode(
                    ThemeMode.dark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s20),
          Material(
            color: colors.surface,
            borderRadius: AppRadius.mdRadius,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  title: Text(
                    'Follow system',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Match Android device theme automatically',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  trailing: Switch(
                    value: followSystem,
                    activeThumbColor: colors.onPrimary,
                    activeTrackColor: colors.primary,
                    onChanged: (enabled) {
                      context.read<SettingsCubit>().setThemeMode(
                        enabled ? ThemeMode.system : ThemeMode.light,
                      );
                    },
                  ),
                ),
                Divider(color: colors.divider, height: 1),
                ListTile(
                  title: Text(
                    'High-contrast monochrome',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Neutral surfaces with restrained Coral Reef accents',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  trailing: Icon(
                    Icons.verified_outlined,
                    color: colors.iconPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.label,
    required this.selected,
    required this.previewBg,
    required this.previewSurface,
    required this.previewAccent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color previewBg;
  final Color previewSurface;
  final Color previewAccent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return Material(
      color: colors.surface,
      borderRadius: AppRadius.mdRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdRadius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            children: [
              Container(
                height: 92,
                padding: const EdgeInsets.all(AppSpacing.s12),
                decoration: BoxDecoration(
                  color: previewBg,
                  borderRadius: AppRadius.smRadius,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 44,
                          height: 8,
                          decoration: BoxDecoration(
                            color: previewAccent,
                            borderRadius: AppRadius.pillRadius,
                          ),
                        ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: previewAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      height: 18,
                      decoration: BoxDecoration(
                        color: previewSurface,
                        borderRadius: AppRadius.smRadius,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_outline_rounded
                        : Icons.circle_outlined,
                    size: 20,
                    color: selected ? colors.primary : colors.iconSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
