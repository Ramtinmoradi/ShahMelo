import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/design_system/widgets/artwork_widget.dart';
import 'package:shahmelo/core/design_system/widgets/state_widgets.dart';
import 'package:shahmelo/core/design_system/widgets/track_tile.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/player/presentation/widgets/track_options_sheet.dart';
import 'package:shahmelo/shared/domain/entities/library_collections.dart';

class AlbumDetailPage extends StatelessWidget {
  const AlbumDetailPage({
    super.key,
    required this.albumId,
    required this.libraryRepository,
  });

  final String albumId;
  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final libState = context.watch<LibraryBloc>().state;
    Album? album;
    for (final candidate in libState.albums) {
      if (candidate.id == albumId) {
        album = candidate;
        break;
      }
    }
    final selectedAlbum = album;

    if (selectedAlbum == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateWidget(
          icon: Icons.album_outlined,
          title: 'Album not found',
          message: 'This album may have been removed from your device.',
          primaryActionLabel: 'Go back',
          onPrimaryAction: () => context.pop(),
        ),
      );
    }

    final currentTrackId = context.select<PlayerBloc, String?>(
      (bloc) => bloc.state.currentTrack?.id,
    );
    final trackCount = selectedAlbum.tracks.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        itemCount: trackCount + 5,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Row(
              children: [
                ArtworkWidget(
                  contentUri: selectedAlbum.artworkContentUri,
                  artworkUri: selectedAlbum.artworkUri,
                  cacheKey: selectedAlbum.artworkCacheKey,
                  size: 88,
                  borderRadius: AppRadius.mdRadius,
                  loader: libraryRepository.loadArtwork,
                  placeholderIcon: Icons.album_outlined,
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedAlbum.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        selectedAlbum.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${selectedAlbum.trackCount} tracks · ${DurationFormatter.formatTotalLabel(selectedAlbum.totalDuration)}',
                        style: AppTypography.duration.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          if (index == 1) return const SizedBox(height: AppSpacing.s20);

          if (index == 2) {
            return Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Play all',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => context.read<PlayerBloc>().add(
                      PlayerPlayQueueRequested(selectedAlbum.tracks),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: SecondaryButton(
                    label: 'Shuffle',
                    icon: Icons.shuffle_rounded,
                    onPressed: () => context.read<PlayerBloc>().add(
                      PlayerPlayQueueRequested(
                        selectedAlbum.tracks,
                        shuffle: true,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          if (index == 3) return const SizedBox(height: AppSpacing.s20);
          if (index == trackCount + 4) {
            return const SizedBox(height: AppSpacing.s24);
          }

          final trackIndex = index - 4;
          final track = selectedAlbum.tracks[trackIndex];
          return Material(
            color: colors.surface,
            borderRadius: BorderRadius.vertical(
              top: trackIndex == 0 ? const Radius.circular(16) : Radius.zero,
              bottom: trackIndex == trackCount - 1
                  ? const Radius.circular(16)
                  : Radius.zero,
            ),
            clipBehavior: Clip.antiAlias,
            child: TrackTile(
              title: track.title,
              artist: track.artist,
              duration: track.duration,
              showArtwork: false,
              trackIndex: track.trackNumber > 0
                  ? track.trackNumber
                  : trackIndex + 1,
              isPlaying: track.id == currentTrackId,
              showDivider: trackIndex < trackCount - 1,
              onTap: () => context.read<PlayerBloc>().add(
                PlayerPlayTrackRequested(track, queue: selectedAlbum.tracks),
              ),
              onMorePressed: () =>
                  showTrackOptionsSheet(context: context, track: track),
            ),
          );
        },
      ),
    );
  }
}
