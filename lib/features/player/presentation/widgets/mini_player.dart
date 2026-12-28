import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/app/router/app_routes.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/artwork_widget.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';

/// Protected Component: matches `01_home_light` / `01_home_dark` Mini Player bar.
/// Keep its exact proportions, outline, radius, progress strip, and circular button.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, required this.libraryRepository});

  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;

    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, state) {
        final track = state.currentTrack;
        if (track == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s8,
            AppSpacing.s16,
            AppSpacing.s8,
          ),
          child: Material(
            color: colors.surfaceElevated,
            borderRadius: AppRadius.lgRadius,
            child: InkWell(
              onTap: () => context.push(AppRoutes.nowPlaying),
              borderRadius: AppRadius.lgRadius,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: colors.divider, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                        vertical: AppSpacing.s8,
                      ),
                      child: Row(
                        children: [
                          ArtworkWidget(
                            contentUri: track.contentUri,
                            artworkUri: track.artworkUri,
                            cacheKey: track.artworkCacheKey,
                            size: AppSpacing.trackArtworkSize,
                            borderRadius: AppRadius.smRadius,
                            loader: libraryRepository.loadArtwork,
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  track.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMedium.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Material(
                            color: colors.primary,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => context.read<PlayerBloc>().add(
                                const PlayerTogglePlayPauseRequested(),
                              ),
                              customBorder: const CircleBorder(),
                              child: SizedBox(
                                width: AppSpacing.s40,
                                height: AppSpacing.s40,
                                child: Icon(
                                  state.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: colors.onPrimary,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 3,
                      width: double.infinity,
                      child: LinearProgressIndicator(
                        value: state.progressFraction,
                        backgroundColor: colors.progressTrack,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.progressActive,
                        ),
                        minHeight: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
