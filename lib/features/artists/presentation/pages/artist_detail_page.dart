import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melora/core/design_system/radius/app_radius.dart';
import 'package:melora/core/design_system/spacing/app_spacing.dart';
import 'package:melora/core/design_system/theme/melora_theme_extension.dart';
import 'package:melora/core/design_system/typography/app_typography.dart';
import 'package:melora/core/design_system/widgets/app_buttons.dart';
import 'package:melora/core/design_system/widgets/artwork_widget.dart';
import 'package:melora/core/design_system/widgets/state_widgets.dart';
import 'package:melora/core/design_system/widgets/track_tile.dart';
import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/features/library/presentation/bloc/library_bloc.dart';
import 'package:melora/features/player/presentation/bloc/player_bloc.dart';
import 'package:melora/features/player/presentation/widgets/track_options_sheet.dart';
import 'package:melora/shared/domain/entities/library_collections.dart';

class ArtistDetailPage extends StatelessWidget {
  const ArtistDetailPage({
    super.key,
    required this.artistId,
    required this.libraryRepository,
  });

  final String artistId;
  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.meloraColors;
    final libState = context.watch<LibraryBloc>().state;
    Artist? artist;
    for (final candidate in libState.artists) {
      if (candidate.id == artistId) {
        artist = candidate;
        break;
      }
    }
    final selectedArtist = artist;

    if (selectedArtist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateWidget(
          icon: Icons.person_outline_rounded,
          title: 'Artist not found',
          message: 'No local tracks match this artist.',
          primaryActionLabel: 'Go back',
          onPrimaryAction: () => context.pop(),
        ),
      );
    }

    final currentTrackId = context.select<PlayerBloc, String?>(
      (bloc) => bloc.state.currentTrack?.id,
    );
    final trackCount = selectedArtist.tracks.length;
    final firstTrack = trackCount == 0 ? null : selectedArtist.tracks.first;
    final artworkCacheKey = firstTrack == null
        ? selectedArtist.artworkContentUri
        : firstTrack.artworkCacheKey;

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
                  contentUri: selectedArtist.artworkContentUri,
                  cacheKey: artworkCacheKey,
                  size: 76,
                  borderRadius: AppRadius.pillRadius,
                  loader: libraryRepository.loadArtwork,
                  placeholderIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedArtist.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        '${selectedArtist.albumCount} albums · ${selectedArtist.trackCount} tracks',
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

          if (index == 1) return const SizedBox(height: AppSpacing.s20);

          if (index == 2) {
            return Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Play all',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => context.read<PlayerBloc>().add(
                      PlayerPlayQueueRequested(selectedArtist.tracks),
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
                        selectedArtist.tracks,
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
          final track = selectedArtist.tracks[trackIndex];
          final trackArtworkKey = track.artworkCacheKey;
          return Material(
            color: colors.surface,
            borderRadius: BorderRadius.vertical(
              top: trackIndex == 0
                  ? const Radius.circular(16)
                  : Radius.zero,
              bottom: trackIndex == trackCount - 1
                  ? const Radius.circular(16)
                  : Radius.zero,
            ),
            clipBehavior: Clip.antiAlias,
            child: TrackTile(
              title: track.title,
              artist: track.album,
              duration: track.duration,
              contentUri: track.contentUri,
              artworkCacheKey: trackArtworkKey,
              artworkLoader: libraryRepository.loadArtwork,
              isPlaying: track.id == currentTrackId,
              showDivider: trackIndex < trackCount - 1,
              onTap: () => context.read<PlayerBloc>().add(
                PlayerPlayTrackRequested(track, queue: selectedArtist.tracks),
              ),
              onMorePressed: () => showTrackOptionsSheet(
                context: context,
                track: track,
              ),
            ),
          );
        },
      ),
    );
  }
}
