import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/app/router/app_routes.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:shahmelo/features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';
import 'package:shahmelo/shared/domain/entities/playlist_and_permission.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final settings = context.watch<SettingsCubit>().state;
    final timer = context.watch<SleepTimerCubit>().state;
    final lib = context.watch<LibraryBloc>().state;

    final permissionLabel = switch (lib.permissionStatus) {
      AudioPermissionStatus.granted => 'Audio access granted',
      AudioPermissionStatus.denied => 'Audio access denied',
      AudioPermissionStatus.permanentlyDenied =>
        'Turned off in Android settings',
      AudioPermissionStatus.notDetermined => 'Not requested yet',
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
              child: Text(
                'Settings',
                style: AppTypography.headlineLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            const _SectionLabel('APPEARANCE'),
            _SettingsGroup(
              children: [
                _SettingsTile(
                  icon: Icons.contrast_rounded,
                  title: 'Theme',
                  subtitle: settings.themeModeLabel,
                  onTap: () => context.push(AppRoutes.appearance),
                ),
              ],
            ),
            const _SectionLabel('PLAYBACK'),
            _SettingsGroup(
              children: [
                _SettingsTile(
                  icon: Icons.bedtime_outlined,
                  title: 'Sleep timer',
                  subtitle: timer.isActive
                      ? DurationFormatter.format(timer.remaining)
                      : 'Off',
                  onTap: () => context.push(AppRoutes.sleepTimer),
                ),
                Divider(color: colors.divider, height: 1),
                ListTile(
                  leading: Icon(
                    Icons.graphic_eq_rounded,
                    color: colors.iconPrimary,
                  ),
                  title: Text(
                    'Gapless playback',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Seamless transitions between tracks',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  trailing: Switch(
                    value: settings.gaplessPlayback,
                    activeThumbColor: colors.onPrimary,
                    activeTrackColor: colors.primary,
                    onChanged: (v) =>
                        context.read<SettingsCubit>().setGaplessPlayback(v),
                  ),
                ),
              ],
            ),
            const _SectionLabel('MUSIC LIBRARY'),
            _SettingsGroup(
              children: [
                _SettingsTile(
                  icon: Icons.refresh_rounded,
                  title: 'Rescan local music',
                  subtitle: '${lib.tracks.length} tracks discovered',
                  onTap: () => context.read<LibraryBloc>().add(
                    const LibraryScanRequested(),
                  ),
                ),
                Divider(color: colors.divider, height: 1),
                _SettingsTile(
                  icon: Icons.folder_outlined,
                  title: 'Storage & permissions',
                  subtitle: permissionLabel,
                  onTap: () => context.read<LibraryBloc>().add(
                    const LibraryAppSettingsOpened(),
                  ),
                ),
              ],
            ),
            const _SectionLabel('ABOUT'),
            _SettingsGroup(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: colors.iconPrimary,
                  ),
                  title: Text(
                    'Shahmelo',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Version 1.0.0 · Offline Local Player',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s24),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.s20,
        bottom: AppSpacing.s8,
      ),
      child: Text(
        text,
        style: AppTypography.labelMedium.copyWith(
          color: context.shahmeloColors.textSecondary,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.shahmeloColors.surface,
      borderRadius: AppRadius.mdRadius,
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return ListTile(
      leading: Icon(icon, color: colors.iconPrimary),
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(color: colors.textPrimary),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.labelMedium.copyWith(color: colors.textSecondary),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: colors.iconSecondary),
      onTap: onTap,
    );
  }
}
