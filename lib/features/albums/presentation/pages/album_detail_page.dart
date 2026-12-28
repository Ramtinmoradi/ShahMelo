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
import 'package:melora/core/utils/duration_formatter.dart';
import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/features/library/presentation/bloc/library_bloc.dart';
import 'package:melora/features/player/presentation/bloc/player_bloc.dart';
import 'package:melora/features/player/presentation/widgets/track_options_sheet.dart';
import 'package:melora/shared/domain/entities/library_collections.dart';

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
    final colors = context.meloraColors;
    final libState = context.watch<LibraryBloc>().state;
    Album? album;
    for (final a in libState.albums) {
      if (a.id == albumId) {
        album = a;
        break;
      }
    }

    if (album == null) {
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
                contentUri: album.artworkContentUri,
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
                      album.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      album.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${album.trackCount} tracks · ${DurationFormatter.formatTotalLabel(album.totalDuration)}',
                      style: AppTypography.duration.copyWith(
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
                    PlayerPlayQueueRequested(album!.tracks),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: SecondaryButton(
                  label: 'Shuffle',
                  icon: Icons.shuffle_rounded,
                  onPressed: () => context.read<PlayerBloc>().add(
                    PlayerPlayQueueRequested(album!.tracks, shuffle: true),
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
              children: List.generate(album.tracks.length, (index) {
                final track = album!.tracks[index];
                return TrackTile(
                  title: track.title,
                  artist: track.artist,
                  duration: track.duration,
                  showArtwork: false,
                  trackIndex: track.trackNumber > 0
                      ? track.trackNumber
                      : index + 1,
                  isPlaying: track.id == currentTrackId,
                  showDivider: index < album.tracks.length - 1,
                  onTap: () => context.read<PlayerBloc>().add(
                    PlayerPlayTrackRequested(track, queue: album!.tracks),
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
