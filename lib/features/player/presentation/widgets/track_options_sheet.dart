import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/app/router/app_routes.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/state_widgets.dart';
import 'package:shahmelo/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

Future<void> showTrackOptionsSheet({
  required BuildContext context,
  required Track track,
}) {
  return showShahmeloBottomSheet<void>(
    context: context,
    child: _TrackOptionsSheetContent(track: track),
  );
}

class _TrackOptionsSheetContent extends StatelessWidget {
  const _TrackOptionsSheetContent({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final isFav = context.watch<FavoritesCubit>().state.isFavorite(track.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s20,
              vertical: AppSpacing.s8,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    '${track.artist} · ${track.album}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(color: colors.divider, height: 1),
          ListTile(
            leading: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: colors.iconPrimary,
            ),
            title: Text(isFav ? 'Remove from favorites' : 'Add to favorites'),
            onTap: () {
              context.read<FavoritesCubit>().toggleFavorite(track);
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: Icon(
              Icons.playlist_add_rounded,
              color: colors.iconPrimary,
            ),
            title: const Text('Add to queue'),
            onTap: () {
              context.read<PlayerBloc>().add(PlayerAddToQueueRequested(track));
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: Icon(Icons.queue_music_rounded, color: colors.iconPrimary),
            title: const Text('Add to playlist'),
            onTap: () {
              Navigator.of(context).pop();
              _showAddToPlaylistPicker(context, track);
            },
          ),
          ListTile(
            leading: Icon(Icons.album_outlined, color: colors.iconPrimary),
            title: const Text('Go to album'),
            onTap: () {
              Navigator.of(context).pop();
              context.push(AppRoutes.albumDetailPath(track.albumId));
            },
          ),
          ListTile(
            leading: Icon(
              Icons.person_outline_rounded,
              color: colors.iconPrimary,
            ),
            title: const Text('Go to artist'),
            onTap: () {
              Navigator.of(context).pop();
              context.push(AppRoutes.artistDetailPath(track.artistId));
            },
          ),
        ],
      ),
    );
  }

  void _showAddToPlaylistPicker(BuildContext context, Track track) {
    final playlists = context.read<PlaylistBloc>().state.playlists;
    showShahmeloBottomSheet<void>(
      context: context,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s20),
              child: Text(
                'Add to playlist',
                style: AppTypography.titleLarge.copyWith(
                  color: context.shahmeloColors.textPrimary,
                ),
              ),
            ),
            if (playlists.isEmpty)
              ListTile(
                leading: const Icon(Icons.add_rounded),
                title: const Text('Create new playlist'),
                onTap: () {
                  Navigator.of(context).pop();
                  context.push(AppRoutes.createPlaylist);
                },
              )
            else
              ...playlists.map(
                (pl) => ListTile(
                  leading: const Icon(Icons.queue_music_rounded),
                  title: Text(pl.name),
                  subtitle: Text('${pl.trackCount} tracks'),
                  onTap: () {
                    context.read<PlaylistBloc>().add(
                      PlaylistTracksAdded(playlistId: pl.id, tracks: [track]),
                    );
                    Navigator.of(context).pop();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
