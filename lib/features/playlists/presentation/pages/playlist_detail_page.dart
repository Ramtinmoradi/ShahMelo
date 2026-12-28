import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/design_system/widgets/state_widgets.dart';
import 'package:shahmelo/core/design_system/widgets/track_tile.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class PlaylistDetailPage extends StatelessWidget {
  const PlaylistDetailPage({
    super.key,
    required this.playlistId,
    required this.libraryRepository,
  });

  final int playlistId;
  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final playlist = context.watch<PlaylistBloc>().state.findById(playlistId);
    final libraryTracks = context.watch<LibraryBloc>().state.tracks;
    final currentTrackId = context.select<PlayerBloc, String?>(
      (bloc) => bloc.state.currentTrack?.id,
    );

    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateWidget(
          icon: Icons.queue_music_rounded,
          title: 'Playlist not found',
          message: 'This playlist may have been deleted.',
          primaryActionLabel: 'Go back',
          onPrimaryAction: () => context.pop(),
        ),
      );
    }

    final byId = {for (final t in libraryTracks) t.id: t};
    final resolvedTracks = playlist.trackRefs
        .map((ref) {
          return byId[ref.trackId] ??
              Track(
                id: ref.trackId,
                contentUri: ref.contentUriSnapshot,
                title: ref.titleSnapshot,
                artist: ref.artistSnapshot,
                album: 'Unavailable',
                albumId: '0',
                artistId: '0',
                duration: Duration(milliseconds: ref.durationMsSnapshot),
                fileSize: 0,
                mimeType: '',
                displayName: '',
                relativePath: '',
                dateModifiedMs: 0,
                isAvailable: false,
              );
        })
        .toList(growable: false);

    final playableTracks = resolvedTracks
        .where((t) => t.isAvailable)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(playlist.name),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'rename') {
                _showRenameDialog(context, playlist.id, playlist.name);
              } else if (value == 'delete') {
                context.read<PlaylistBloc>().add(PlaylistDeleted(playlist.id));
                context.pop();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Rename playlist')),
              PopupMenuItem(value: 'delete', child: Text('Delete playlist')),
            ],
          ),
        ],
      ),
      body: resolvedTracks.isEmpty
          ? EmptyStateWidget(
              icon: Icons.queue_music_rounded,
              title: 'Playlist is empty',
              message: 'Add local songs from the Library track menu.',
              primaryActionLabel: 'Go back',
              onPrimaryAction: () => context.pop(),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${playlist.trackCount} tracks · ${DurationFormatter.formatTotalLabel(playlist.totalDuration)}',
                        style: AppTypography.duration.copyWith(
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
                              onPressed: playableTracks.isEmpty
                                  ? null
                                  : () => context.read<PlayerBloc>().add(
                                      PlayerPlayQueueRequested(playableTracks),
                                    ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: SecondaryButton(
                              label: 'Shuffle',
                              icon: Icons.shuffle_rounded,
                              onPressed: playableTracks.isEmpty
                                  ? null
                                  : () => context.read<PlayerBloc>().add(
                                      PlayerPlayQueueRequested(
                                        playableTracks,
                                        shuffle: true,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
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
                        itemCount: resolvedTracks.length,
                        onReorderItem: (oldIndex, newIndex) {
                          context.read<PlaylistBloc>().add(
                            PlaylistTracksReordered(
                              playlistId: playlist.id,
                              oldIndex: oldIndex,
                              newIndex: newIndex,
                            ),
                          );
                        },
                        itemBuilder: (context, index) {
                          final track = resolvedTracks[index];
                          return TrackTile(
                            key: ValueKey('${playlist.id}-${track.id}'),
                            title: track.title,
                            artist: track.artist,
                            duration: track.duration,
                            contentUri: track.contentUri,
                            artworkUri: track.artworkUri,
                            artworkCacheKey: track.artworkCacheKey,
                            artworkLoader: libraryRepository.loadArtwork,
                            isPlaying: track.id == currentTrackId,
                            isUnavailable: !track.isAvailable,
                            showDragHandle: true,
                            dragHandleIndex: index,
                            showDivider: index < resolvedTracks.length - 1,
                            onTap: track.isAvailable
                                ? () => context.read<PlayerBloc>().add(
                                    PlayerPlayTrackRequested(
                                      track,
                                      queue: playableTracks,
                                    ),
                                  )
                                : null,
                            onRemovePressed: () =>
                                context.read<PlaylistBloc>().add(
                                  PlaylistTrackRemoved(
                                    playlistId: playlist.id,
                                    trackId: track.id,
                                  ),
                                ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
              ],
            ),
    );
  }

  void _showRenameDialog(BuildContext context, int id, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final next = controller.text.trim();
              if (next.isNotEmpty) {
                context.read<PlaylistBloc>().add(
                  PlaylistRenamed(playlistId: id, name: next),
                );
              }
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
