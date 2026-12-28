import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/design_system/widgets/state_widgets.dart';
import 'package:shahmelo/core/design_system/widgets/track_tile.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/player/presentation/widgets/track_options_sheet.dart';
import 'package:shahmelo/shared/domain/entities/library_collections.dart';

class FolderDetailPage extends StatelessWidget {
  const FolderDetailPage({
    super.key,
    required this.relativePath,
    required this.libraryRepository,
  });

  final String relativePath;
  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final libState = context.watch<LibraryBloc>().state;
    AudioFolder? folder;
    for (final candidate in libState.folders) {
      if (candidate.relativePath == relativePath) {
        folder = candidate;
        break;
      }
    }
    final selectedFolder = folder;

    if (selectedFolder == null || selectedFolder.tracks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(relativePath)),
        body: EmptyStateWidget(
          icon: Icons.folder_off_outlined,
          title: 'Folder is empty',
          message: 'No readable audio files were found in this folder.',
          primaryActionLabel: 'Rescan library',
          onPrimaryAction: () =>
              context.read<LibraryBloc>().add(const LibraryScanRequested()),
        ),
      );
    }

    final currentTrackId = context.select<PlayerBloc, String?>(
      (bloc) => bloc.state.currentTrack?.id,
    );
    final trackCount = selectedFolder.tracks.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(selectedFolder.name),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        itemCount: trackCount + 5,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(
              '${selectedFolder.relativePath} · ${selectedFolder.trackCount} tracks',
              style: AppTypography.labelMedium.copyWith(
                color: colors.textSecondary,
              ),
            );
          }

          if (index == 1) return const SizedBox(height: AppSpacing.s16);

          if (index == 2) {
            return Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Play all',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => context.read<PlayerBloc>().add(
                      PlayerPlayQueueRequested(selectedFolder.tracks),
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
                        selectedFolder.tracks,
                        shuffle: true,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          if (index == 3) return const SizedBox(height: AppSpacing.s16);
          if (index == trackCount + 4) {
            return const SizedBox(height: AppSpacing.s24);
          }
          final trackIndex = index - 4;
          final track = selectedFolder.tracks[trackIndex];
          final artworkCacheKey = track.artworkCacheKey;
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
              contentUri: track.contentUri,
              artworkUri: track.artworkUri,
              artworkCacheKey: artworkCacheKey,
              artworkLoader: libraryRepository.loadArtwork,
              isPlaying: track.id == currentTrackId,
              showDivider: trackIndex < trackCount - 1,
              onTap: () => context.read<PlayerBloc>().add(
                PlayerPlayTrackRequested(track, queue: selectedFolder.tracks),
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
