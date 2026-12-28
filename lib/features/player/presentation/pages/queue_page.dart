import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/state_widgets.dart';
import 'package:shahmelo/core/design_system/widgets/track_tile.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';

class QueuePage extends StatelessWidget {
  const QueuePage({super.key, required this.libraryRepository});

  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Up next'),
        centerTitle: true,
        actions: [
          BlocBuilder<PlayerBloc, PlayerState>(
            builder: (context, state) {
              if (state.queue.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => context.read<PlayerBloc>().add(
                  const PlayerClearQueueRequested(),
                ),
                child: Text(
                  'Clear',
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<PlayerBloc, PlayerState>(
        builder: (context, state) {
          if (state.queue.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.queue_music_rounded,
              title: 'Queue is empty',
              message:
                  'Select a song from your local library to start listening.',
              primaryActionLabel: 'Go to library',
              onPrimaryAction: () => context.pop(),
            );
          }

          final totalDuration = state.queue.fold(
            Duration.zero,
            (sum, t) => sum + t.duration,
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (state.currentTrack != null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s20,
                    AppSpacing.s12,
                    AppSpacing.s20,
                    AppSpacing.s8,
                  ),
                  child: Text(
                    'Now playing',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadius.mdRadius,
                    child: TrackTile(
                      title: state.currentTrack!.title,
                      artist: state.currentTrack!.artist,
                      duration: state.currentTrack!.duration,
                      contentUri: state.currentTrack!.contentUri,
                      artworkUri: state.currentTrack!.artworkUri,
                      artworkCacheKey: state.currentTrack!.artworkCacheKey,
                      artworkLoader: libraryRepository.loadArtwork,
                      isPlaying: true,
                      onTap: () => context.pop(),
                    ),
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s20,
                  AppSpacing.s20,
                  AppSpacing.s8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Next in queue',
                      style: AppTypography.labelMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    Text(
                      '${state.queue.length} tracks · ${DurationFormatter.formatTotalLabel(totalDuration)}',
                      style: AppTypography.duration.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                  ),
                  child: Material(
                    color: colors.surface,
                    borderRadius: AppRadius.mdRadius,
                    clipBehavior: Clip.antiAlias,
                    child: ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      itemCount: state.queue.length,
                      onReorderItem: (oldIndex, newIndex) {
                        context.read<PlayerBloc>().add(
                          PlayerReorderQueueRequested(oldIndex, newIndex),
                        );
                      },
                      itemBuilder: (context, index) {
                        final track = state.queue[index];
                        return TrackTile(
                          key: ValueKey('${track.id}-$index'),
                          title: track.title,
                          artist: track.artist,
                          duration: track.duration,
                          contentUri: track.contentUri,
                          artworkUri: track.artworkUri,
                          artworkCacheKey: track.artworkCacheKey,
                          artworkLoader: libraryRepository.loadArtwork,
                          showDragHandle: true,
                          dragHandleIndex: index,
                          showDivider: index < state.queue.length - 1,
                          onTap: () => context.read<PlayerBloc>().add(
                            PlayerSkipToIndexRequested(index),
                          ),
                          onRemovePressed: () => context.read<PlayerBloc>().add(
                            PlayerRemoveFromQueueRequested(index),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
            ],
          );
        },
      ),
    );
  }
}
