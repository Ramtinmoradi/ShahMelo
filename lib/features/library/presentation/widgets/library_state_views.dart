import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melora/core/design_system/radius/app_radius.dart';
import 'package:melora/core/design_system/spacing/app_spacing.dart';
import 'package:melora/core/design_system/theme/melora_theme_extension.dart';
import 'package:melora/core/design_system/typography/app_typography.dart';
import 'package:melora/core/design_system/widgets/app_buttons.dart';
import 'package:melora/core/design_system/widgets/melora_logo_mark.dart';
import 'package:melora/core/design_system/widgets/state_widgets.dart';
import 'package:melora/features/library/presentation/bloc/library_bloc.dart';

class LibraryStateView extends StatelessWidget {
  const LibraryStateView({
    super.key,
    required this.state,
  });

  final LibraryState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LibraryBloc>();
    return switch (state.status) {
      LibraryStatus.permissionRequired => _PermissionRationaleView(
          onAllow: () => bloc.add(const LibraryPermissionRequested()),
        ),
      LibraryStatus.permissionDenied => EmptyStateWidget(
          icon: Icons.folder_off_outlined,
          title: 'Permission denied',
          message:
              'Melora needs local audio permission to find and play music stored on your device.',
          primaryActionLabel: 'Allow Audio Access',
          onPrimaryAction: () => bloc.add(const LibraryPermissionRequested()),
          secondaryActionLabel: 'Retry check',
          onSecondaryAction: () => bloc.add(const LibraryInitialized()),
        ),
      LibraryStatus.permissionPermanentlyDenied => EmptyStateWidget(
          icon: Icons.settings_outlined,
          title: 'Permission required',
          message:
              'Audio access is turned off in Android settings. Open App Settings > Permissions > Music and audio to enable it.',
          primaryActionLabel: 'Open App Settings',
          onPrimaryAction: () => bloc.add(const LibraryAppSettingsOpened()),
          secondaryActionLabel: 'Check again',
          onSecondaryAction: () => bloc.add(const LibraryInitialized()),
        ),
      LibraryStatus.scanning => _ScanningMusicView(
          scannedCount: state.scannedCount,
        ),
      LibraryStatus.empty => EmptyStateWidget(
          icon: Icons.library_music_outlined,
          title: 'No local music found',
          message:
              'Add MP3, FLAC, WAV, or M4A audio files to your Android device and scan again.',
          primaryActionLabel: 'Scan music',
          onPrimaryAction: () => bloc.add(const LibraryScanRequested()),
        ),
      LibraryStatus.scanFailed => ErrorStateWidget(
          title: 'Music scan failed',
          message: state.errorMessage ??
              'Melora could not read your local MediaStore library. Check permissions and try again.',
          primaryActionLabel: 'Retry scan',
          onPrimaryAction: () => bloc.add(const LibraryScanRequested()),
          secondaryActionLabel: 'Check permissions',
          onSecondaryAction: () => bloc.add(const LibraryInitialized()),
        ),
      _ => const LoadingStateWidget(message: 'Checking local library...'),
    };
  }
}

class _PermissionRationaleView extends StatelessWidget {
  const _PermissionRationaleView({required this.onAllow});

  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final colors = context.meloraColors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const MeloraLogoMark(size: 24),
                const SizedBox(width: AppSpacing.s12),
                Text(
                  'Melora',
                  style: AppTypography.titleLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.mdRadius,
              ),
              child: Icon(
                Icons.audio_file_outlined,
                size: 28,
                color: colors.iconPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s20),
            Text(
              'Access local audio files',
              style: AppTypography.headlineLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Melora needs permission to read music and audio stored on your Android device so it can build your offline library.',
              style: AppTypography.bodyRegular.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s24),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.mdRadius,
              ),
              child: Column(
                children: const [
                  _RationaleRow(
                    icon: Icons.offline_pin_outlined,
                    title: '100% offline playback',
                    subtitle:
                        'No internet connection, account, or cloud sync required.',
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  _RationaleRow(
                    icon: Icons.folder_outlined,
                    title: 'Audio folders only',
                    subtitle:
                        'Melora only scans audio formats like MP3, FLAC, WAV, and M4A.',
                  ),
                ],
              ),
            ),
            const Spacer(),
            PrimaryButton(
              label: 'Allow Audio Access',
              onPressed: onAllow,
              expand: true,
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
        ),
      ),
    );
  }
}

class _RationaleRow extends StatelessWidget {
  const _RationaleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.meloraColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: colors.iconPrimary),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.labelMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScanningMusicView extends StatelessWidget {
  const _ScanningMusicView({required this.scannedCount});

  final int scannedCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.meloraColors;
    final label = scannedCount > 0
        ? '$scannedCount audio files discovered so far'
        : 'Querying Android MediaStore...';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              strokeWidth: 3,
              color: colors.primary,
              backgroundColor: colors.progressTrack,
            ),
            const SizedBox(height: AppSpacing.s20),
            Text(
              'Scanning music',
              style: AppTypography.headlineLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(
                color: colors.textSecondary,
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
