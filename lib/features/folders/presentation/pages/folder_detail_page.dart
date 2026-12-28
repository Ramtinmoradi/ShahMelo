import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melora/core/design_system/radius/app_radius.dart';
import 'package:melora/core/design_system/spacing/app_spacing.dart';
import 'package:melora/core/design_system/theme/melora_theme_extension.dart';
import 'package:melora/core/design_system/typography/app_typography.dart';
import 'package:melora/core/design_system/widgets/app_buttons.dart';
import 'package:melora/core/design_system/widgets/state_widgets.dart';
import 'package:melora/core/design_system/widgets/track_tile.dart';
import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/features/library/presentation/bloc/library_bloc.dart';
import 'package:melora/features/player/presentation/bloc/player_bloc.dart';
import 'package:melora/features/player/presentation/widgets/track_options_sheet.dart';
import 'package:melora/shared/domain/entities/library_collections.dart';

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
    final colors = context.meloraColors;
    final libState = context.watch<LibraryBloc>().state;
    AudioFolder? folder;
    for (final f in libState.folders) {
      if (f.relativePath == relativePath) {
        folder = f;
        break;
      }
    }

    if (folder == null || folder.tracks.isEmpty) {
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

    final currentTrackId = context.watch<PlayerBloc>().state.currentTrack?.id;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(folder.name),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        children: [
          Text(
            '${folder.relativePath} · ${folder.trackCount} tracks',
            style: AppTypography.labelMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Play all',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => context.read<PlayerBloc>().add(
                        PlayerPlayQueueRequested(folder!.tracks),
                      ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: SecondaryButton(
                  label: 'Shuffle',
                  icon: Icons.shuffle_rounded,
                  onPressed: () => context.read<PlayerBloc>().add(
                        PlayerPlayQueueRequested(folder!.tracks, shuffle: true),
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Material(
            color: colors.surface,
            borderRadius: AppRadius.mdRadius,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: List.generate(folder.tracks.length, (index) {
                final track = folder!.tracks[index];
                return TrackTile(
                  title: track.title,
                  artist: track.artist,
                  duration: track.duration,
                  contentUri: track.contentUri,
                  artworkLoader: libraryRepository.loadArtwork,
                  isPlaying: track.id == currentTrackId,
                  showDivider: index < folder.tracks.length - 1,
                  onTap: () => context.read<PlayerBloc>().add(
                        PlayerPlayTrackRequested(track, queue: folder!.tracks),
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
