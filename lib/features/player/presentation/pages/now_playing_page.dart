import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shahmelo/app/router/app_routes.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/design_system/widgets/artwork_widget.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/player/domain/entities/repeat_mode_option.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/player/presentation/widgets/track_options_sheet.dart';
import 'package:shahmelo/features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';

/// Protected Screen: matches `08_now_playing_light` / `08_now_playing_dark`.
/// Do not alter layout hierarchy, artwork proportions, transport controls, or spacing.
class NowPlayingPage extends StatelessWidget {
  const NowPlayingPage({super.key, required this.libraryRepository});

  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: BlocConsumer<PlayerBloc, PlayerState>(
          listenWhen: (prev, curr) =>
              curr.errorMessage != null &&
              curr.errorMessage != prev.errorMessage,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Unable to play track'),
                action: SnackBarAction(
                  label: 'Skip',
                  onPressed: () {
                    context.read<PlayerBloc>().add(
                      const PlayerSkipNextRequested(),
                    );
                  },
                ),
              ),
            );
          },
          builder: (context, state) {
            final track = state.currentTrack;
            if (track == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.music_note_rounded,
                      size: 40,
                      color: colors.iconSecondary,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Text(
                      'No track playing',
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    SecondaryButton(
                      label: 'Browse library',
                      onPressed: () => context.go(AppRoutes.library),
                    ),
                  ],
                ),
              );
            }

            final durationMs = state.duration.inMilliseconds > 0
                ? state.duration.inMilliseconds.toDouble()
                : 1.0;
            final positionMs = state.position.inMilliseconds.toDouble().clamp(
              0.0,
              durationMs,
            );

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s20,
                vertical: AppSpacing.s8,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppIconButton(
                        icon: Icons.keyboard_arrow_down_rounded,
                        iconSize: 26,
                        size: AppSpacing.s40,
                        tooltip: 'Collapse player',
                        onPressed: () => context.pop(),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              'Playing from album',
                              style: AppTypography.captionRegular.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              track.album,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMedium.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppIconButton(
                        icon: Icons.more_vert_rounded,
                        iconSize: 22,
                        size: AppSpacing.s40,
                        tooltip: 'Track options',
                        onPressed: () => showTrackOptionsSheet(
                          context: context,
                          track: track,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final maxArtwork = (constraints.maxHeight * 0.56).clamp(
                          180.0,
                          353.0,
                        );
                        final size = constraints.maxWidth < maxArtwork
                            ? constraints.maxWidth
                            : maxArtwork;

                        return Center(
                          child: Container(
                            width: size,
                            height: size,
                            decoration: BoxDecoration(
                              borderRadius: AppRadius.playerArtworkRadius,
                              border: Border.all(
                                color: colors.divider,
                                width: 1,
                              ),
                              color: colors.surface,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ArtworkWidget(
                              contentUri: track.contentUri,
                              artworkUri: track.artworkUri,
                              cacheKey: track.artworkCacheKey,
                              size: size,
                              borderRadius: AppRadius.playerArtworkRadius,
                              loader: libraryRepository.loadArtwork,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.headlineLarge.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                GestureDetector(
                                  onTap: () => context.push(
                                    AppRoutes.artistDetailPath(track.artistId),
                                  ),
                                  child: Text(
                                    track.artist,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.titleMedium.copyWith(
                                      color: colors.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          BlocBuilder<FavoritesCubit, FavoritesState>(
                            builder: (context, favState) {
                              final isFav = favState.isFavorite(track.id);
                              return AppIconButton(
                                icon: isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: AppSpacing.minTouchTarget,
                                iconSize: 24,
                                color: isFav
                                    ? colors.accentCoral
                                    : colors.iconSecondary,
                                tooltip: isFav
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                onPressed: () => context
                                    .read<FavoritesCubit>()
                                    .toggleFavorite(track),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s20),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4,
                          activeTrackColor: colors.progressActive,
                          inactiveTrackColor: colors.progressTrack,
                          thumbColor: colors.primary,
                          overlayColor: colors.primary.withValues(alpha: 0.12),
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                        ),
                        child: Slider(
                          value: positionMs,
                          min: 0,
                          max: durationMs,
                          onChanged: (value) {
                            context.read<PlayerBloc>().add(
                              PlayerSeekRequested(
                                Duration(milliseconds: value.round()),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s4,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DurationFormatter.format(state.position),
                              style: AppTypography.duration.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            Text(
                              DurationFormatter.format(state.duration),
                              style: AppTypography.duration.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppIconButton(
                            icon: Icons.shuffle_rounded,
                            size: AppSpacing.minTouchTarget,
                            iconSize: 22,
                            color: state.shuffleEnabled
                                ? colors.primary
                                : colors.iconSecondary,
                            tooltip: 'Shuffle',
                            onPressed: () => context.read<PlayerBloc>().add(
                              const PlayerToggleShuffleRequested(),
                            ),
                          ),
                          AppIconButton(
                            icon: Icons.skip_previous_rounded,
                            size: AppSpacing.primaryTouchTarget,
                            iconSize: 32,
                            color: colors.iconPrimary,
                            tooltip: 'Previous track',
                            onPressed: () => context.read<PlayerBloc>().add(
                              const PlayerSkipPreviousRequested(),
                            ),
                          ),
                          Material(
                            color: colors.primary,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => context.read<PlayerBloc>().add(
                                const PlayerTogglePlayPauseRequested(),
                              ),
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: AppSpacing.s64,
                                height: AppSpacing.s64,
                                child: Icon(
                                  state.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: colors.onPrimary,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                          AppIconButton(
                            icon: Icons.skip_next_rounded,
                            size: AppSpacing.primaryTouchTarget,
                            iconSize: 32,
                            color: colors.iconPrimary,
                            tooltip: 'Next track',
                            onPressed: () => context.read<PlayerBloc>().add(
                              const PlayerSkipNextRequested(),
                            ),
                          ),
                          AppIconButton(
                            icon: state.repeatMode == RepeatModeOption.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                            size: AppSpacing.minTouchTarget,
                            iconSize: 22,
                            color: state.repeatMode != RepeatModeOption.off
                                ? colors.primary
                                : colors.iconSecondary,
                            tooltip: 'Repeat mode',
                            onPressed: () => context.read<PlayerBloc>().add(
                              const PlayerCycleRepeatRequested(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BlocBuilder<SleepTimerCubit, SleepTimerState>(
                            builder: (context, timerState) {
                              final label = timerState.isActive
                                  ? DurationFormatter.format(
                                      timerState.remaining,
                                    )
                                  : 'Timer';
                              return TextButton.icon(
                                onPressed: () =>
                                    context.push(AppRoutes.sleepTimer),
                                style: TextButton.styleFrom(
                                  foregroundColor: timerState.isActive
                                      ? colors.primary
                                      : colors.textSecondary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.s12,
                                    vertical: AppSpacing.s8,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.bedtime_outlined,
                                  size: 20,
                                ),
                                label: Text(
                                  label,
                                  style: AppTypography.labelMedium.copyWith(
                                    fontFeatures: AppTypography.tabularFigures,
                                  ),
                                ),
                              );
                            },
                          ),
                          Text(
                            DurationFormatter.formatAudioBadge(track.mimeType),
                            style: AppTypography.duration.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => context.push(AppRoutes.queue),
                            style: TextButton.styleFrom(
                              foregroundColor: colors.textPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s12,
                                vertical: AppSpacing.s8,
                              ),
                            ),
                            icon: const Icon(
                              Icons.queue_music_rounded,
                              size: 20,
                            ),
                            label: const Text(
                              'Queue',
                              style: AppTypography.labelMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
