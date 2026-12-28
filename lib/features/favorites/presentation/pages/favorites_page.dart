import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/design_system/widgets/state_widgets.dart';
import 'package:shahmelo/core/design_system/widgets/track_tile.dart';
import 'package:shahmelo/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.libraryRepository});

  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final favIds = context.watch<FavoritesCubit>().state.favoriteIds;
    final allTracks = context.watch<LibraryBloc>().state.tracks;
    final favTracks = allTracks
        .where((track) => favIds.contains(track.id))
        .toList(growable: false);
    final currentTrackId = context.select<PlayerBloc, String?>(
      (bloc) => bloc.state.currentTrack?.id,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Favorites'),
      ),
      body: favTracks.isEmpty
          ? EmptyStateWidget(
              icon: Icons.favorite_border_rounded,
              title: 'No favorites yet',
              message:
                  'Tap the heart icon on any song to keep it here offline.',
              primaryActionLabel: 'Browse library',
              onPrimaryAction: () => context.pop(),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              itemCount: favTracks.length + 5,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Text(
                    '${favTracks.length} saved tracks',
                    style: AppTypography.duration.copyWith(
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
                            PlayerPlayQueueRequested(favTracks),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: SecondaryButton(
                          label: 'Shuffle',
                          icon: Icons.shuffle_rounded,
                          onPressed: () => context.read<PlayerBloc>().add(
                            PlayerPlayQueueRequested(favTracks, shuffle: true),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                if (index == 3) return const SizedBox(height: AppSpacing.s16);
                if (index == favTracks.length + 4) {
                  return const SizedBox(height: AppSpacing.s24);
                }

                final trackIndex = index - 4;
                final track = favTracks[trackIndex];
                final artworkCacheKey = track.artworkCacheKey;
                return Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.vertical(
                    top: trackIndex == 0
                        ? const Radius.circular(16)
                        : Radius.zero,
                    bottom: trackIndex == favTracks.length - 1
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
                    isFavorite: true,
                    showDivider: trackIndex < favTracks.length - 1,
                    onTap: () => context.read<PlayerBloc>().add(
                      PlayerPlayTrackRequested(track, queue: favTracks),
                    ),
                    onFavoritePressed: () =>
                        context.read<FavoritesCubit>().toggleFavorite(track),
                  ),
                );
              },
            ),
    );
  }
}
