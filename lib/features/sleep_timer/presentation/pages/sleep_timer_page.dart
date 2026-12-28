import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';

class SleepTimerPage extends StatelessWidget {
  const SleepTimerPage({super.key});

  static const List<({String label, Duration duration})> _presets = [
    (label: '5 min', duration: Duration(minutes: 5)),
    (label: '15 min', duration: Duration(minutes: 15)),
    (label: '30 min', duration: Duration(minutes: 30)),
    (label: '45 min', duration: Duration(minutes: 45)),
    (label: '1 hour', duration: Duration(minutes: 60)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final currentTrackTitle =
        context.watch<PlayerBloc>().state.currentTrack?.title ??
        'current track';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Sleep Timer'),
      ),
      body: BlocBuilder<SleepTimerCubit, SleepTimerState>(
        builder: (context, state) {
          final displayedDuration = state.isActive
              ? state.remaining
              : state.selectedDuration;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.s20),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s24),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.lgRadius,
                ),
                child: Column(
                  children: [
                    Container(
                      width: AppSpacing.s48,
                      height: AppSpacing.s48,
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.bedtime_outlined,
                        color: colors.iconPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      DurationFormatter.format(displayedDuration),
                      style: AppTypography.displayLarge.copyWith(
                        color: colors.textPrimary,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      state.isActive
                          ? 'Playback will pause when timer ends'
                          : 'Select a duration to pause playback automatically',
                      textAlign: TextAlign.center,
                      style: AppTypography.labelMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    ClipRRect(
                      borderRadius: AppRadius.pillRadius,
                      child: LinearProgressIndicator(
                        value: state.isActive ? state.progressFraction : 0,
                        minHeight: 5,
                        backgroundColor: colors.progressTrack,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.progressActive,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              Text(
                'PRESET DURATIONS',
                style: AppTypography.labelMedium.copyWith(
                  color: colors.textSecondary,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSpacing.s8,
                mainAxisSpacing: AppSpacing.s8,
                childAspectRatio: 2.3,
                children: [
                  ..._presets.map((preset) {
                    final selected = state.selectedDuration == preset.duration;
                    return Material(
                      color: selected ? colors.primary : colors.surface,
                      borderRadius: AppRadius.mdRadius,
                      child: InkWell(
                        borderRadius: AppRadius.mdRadius,
                        onTap: () => context
                            .read<SleepTimerCubit>()
                            .selectPreset(preset.duration),
                        child: Center(
                          child: Text(
                            preset.label,
                            style: AppTypography.bodyMedium.copyWith(
                              color: selected
                                  ? colors.onPrimary
                                  : colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  Material(
                    color: colors.surface,
                    borderRadius: AppRadius.mdRadius,
                    child: InkWell(
                      borderRadius: AppRadius.mdRadius,
                      onTap: () => _showCustomDurationDialog(context),
                      child: Center(
                        child: Text(
                          'Custom',
                          style: AppTypography.bodyMedium.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s20),
              Material(
                color: colors.surface,
                borderRadius: AppRadius.mdRadius,
                child: ListTile(
                  title: Text(
                    'Stop after current track',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Finish $currentTrackTitle before pausing',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  trailing: Switch(
                    value: state.stopAfterCurrentTrack,
                    activeThumbColor: colors.onPrimary,
                    activeTrackColor: colors.primary,
                    onChanged: (v) => context
                        .read<SleepTimerCubit>()
                        .toggleStopAfterCurrentTrack(v),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              PrimaryButton(
                label: 'Start Timer',
                expand: true,
                onPressed: () => context.read<SleepTimerCubit>().startTimer(),
              ),
              const SizedBox(height: AppSpacing.s12),
              SecondaryButton(
                label: 'Cancel Timer',
                expand: true,
                onPressed: () => context.read<SleepTimerCubit>().cancelTimer(),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCustomDurationDialog(BuildContext context) {
    final controller = TextEditingController(text: '20');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Custom minutes'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Minutes (e.g. 20)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final minutes = int.tryParse(controller.text.trim());
              if (minutes != null && minutes > 0) {
                context.read<SleepTimerCubit>().selectPreset(
                  Duration(minutes: minutes),
                );
              }
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }
}
