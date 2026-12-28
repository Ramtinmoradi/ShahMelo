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
import 'package:melora/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/features/library/presentation/bloc/library_bloc.dart';
import 'package:melora/features/player/presentation/bloc/player_bloc.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.libraryRepository});

  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.meloraColors;
    final favIds = context.watch<FavoritesCubit>().state.favoriteIds;
    final allTracks = context.watch<LibraryBloc>().state.tracks;
    final favTracks = allTracks
        .where((t) => favIds.contains(t.id))
        .toList(growable: false);
    final currentTrackId = context.watch<PlayerBloc>().state.currentTrack?.id;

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
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              children: [
                Text(
                  '${favTracks.length} saved tracks',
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
                ),
                const SizedBox(height: AppSpacing.s16),
                Material(
                  color: colors.surface,
                  borderRadius: AppRadius.mdRadius,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: List.generate(favTracks.length, (index) {
                      final track = favTracks[index];
                      return TrackTile(
                        title: track.title,
                        artist: track.artist,
                        duration: track.duration,
                        contentUri: track.contentUri,
                        artworkLoader: libraryRepository.loadArtwork,
                        isPlaying: track.id == currentTrackId,
                        isFavorite: true,
                        showDivider: index < favTracks.length - 1,
                        onTap: () => context.read<PlayerBloc>().add(
                          PlayerPlayTrackRequested(track, queue: favTracks),
                        ),
                        onFavoritePressed: () => context
                            .read<FavoritesCubit>()
                            .toggleFavorite(track),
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
