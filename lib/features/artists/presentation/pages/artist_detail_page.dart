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
    for (final a in libState.artists) {
      if (a.id == artistId) {
        artist = a;
        break;
      }
    }

    if (artist == null) {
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

    final currentTrackId = context.watch<PlayerBloc>().state.currentTrack?.id;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        children: [
          Row(
            children: [
              ArtworkWidget(
                contentUri: artist.artworkContentUri,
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
                      artist.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      '${artist.albumCount} albums · ${artist.trackCount} tracks',
                      style: AppTypography.labelMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s20),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Play all',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => context.read<PlayerBloc>().add(
                        PlayerPlayQueueRequested(artist!.tracks),
                      ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: SecondaryButton(
                  label: 'Shuffle',
                  icon: Icons.shuffle_rounded,
                  onPressed: () => context.read<PlayerBloc>().add(
                        PlayerPlayQueueRequested(artist!.tracks, shuffle: true),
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
              children: List.generate(artist.tracks.length, (index) {
                final track = artist!.tracks[index];
                return TrackTile(
                  title: track.title,
                  artist: track.album,
                  duration: track.duration,
                  contentUri: track.contentUri,
                  artworkLoader: libraryRepository.loadArtwork,
                  isPlaying: track.id == currentTrackId,
                  showDivider: index < artist.tracks.length - 1,
                  onTap: () => context.read<PlayerBloc>().add(
                        PlayerPlayTrackRequested(track, queue: artist!.tracks),
                      ),
                  onMorePressed: () =>
                      showTrackOptionsSheet(context: context, track: track),
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }
}
