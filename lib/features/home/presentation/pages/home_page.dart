import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/app/router/app_routes.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/design_system/widgets/artwork_widget.dart';
import 'package:shahmelo/core/design_system/widgets/shahmelo_logo_mark.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/library/presentation/widgets/library_state_views.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/playlists/presentation/bloc/playlist_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.libraryRepository});

  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LibraryBloc, LibraryState>(
          builder: (context, libState) {
            if (libState.status != LibraryStatus.loaded) {
              return LibraryStateView(state: libState);
            }

            final recentTracks = libState.recentlyPlayedTracks.take(3).toList();
            final playlists = context.watch<PlaylistBloc>().state.playlists;
            final favCount = context
                .watch<FavoritesCubit>()
                .state
                .favoriteIds
                .length;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s20,
                      AppSpacing.s12,
                      AppSpacing.s12,
                      AppSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        const ShahmeloLogoMark(size: 24),
                        const SizedBox(width: AppSpacing.s12),
                        Text(
                          'Shahmelo',
                          style: AppTypography.headlineLarge.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        AppIconButton(
                          icon: Icons.search_rounded,
                          tooltip: 'Search local music',
                          onPressed: () => context.push(AppRoutes.search),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s20,
                  ),
                  sliver: SliverList.list(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recently played',
                            style: AppTypography.titleLarge.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go(AppRoutes.library),
                            child: Text(
                              'See all',
                              style: AppTypography.labelMedium.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Row(
                        children: recentTracks.asMap().entries.map((entry) {
                          final index = entry.key;
                          final track = entry.value;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: index < recentTracks.length - 1
                                    ? AppSpacing.s12
                                    : 0,
                              ),
                              child: GestureDetector(
                                onTap: () => context.read<PlayerBloc>().add(
                                  PlayerPlayTrackRequested(
                                    track,
                                    queue: libState.tracks,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 1,
                                      child: LayoutBuilder(
                                        builder: (ctx, c) => ArtworkWidget(
                                          contentUri: track.contentUri,
                                          size: c.maxWidth,
                                          borderRadius: AppRadius.mdRadius,
                                          loader: libraryRepository.loadArtwork,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s8),
                                    Text(
                                      track.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      track.artist,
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
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Text(
                        'Your library',
                        style: AppTypography.titleLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Row(
                        children: [
                          Expanded(
                            child: _LibrarySummaryCard(
                              icon: Icons.music_note_rounded,
                              title: 'All songs',
                              countLabel: '${libState.tracks.length}',
                              onTap: () =>
                                  context.go('${AppRoutes.library}?tab=0'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: _LibrarySummaryCard(
                              icon: Icons.album_outlined,
                              title: 'Albums',
                              countLabel: '${libState.albums.length}',
                              onTap: () =>
                                  context.go('${AppRoutes.library}?tab=1'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Row(
                        children: [
                          Expanded(
                            child: _LibrarySummaryCard(
                              icon: Icons.person_outline_rounded,
                              title: 'Artists',
                              countLabel: '${libState.artists.length}',
                              onTap: () =>
                                  context.go('${AppRoutes.library}?tab=2'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: _LibrarySummaryCard(
                              icon: Icons.folder_outlined,
                              title: 'Folders',
                              countLabel: '${libState.folders.length}',
                              onTap: () =>
                                  context.go('${AppRoutes.library}?tab=3'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Your playlists',
                            style: AppTypography.titleLarge.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go(AppRoutes.playlists),
                            child: Text(
                              'Manage',
                              style: AppTypography.labelMedium.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      _PlaylistShortcutCard(
                        title: 'Favorites',
                        subtitle: '$favCount tracks',
                        isFavorites: true,
                        onTap: () => context.push(AppRoutes.favorites),
                      ),
                      ...playlists
                          .take(3)
                          .map(
                            (playlist) => Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.s12,
                              ),
                              child: _PlaylistShortcutCard(
                                title: playlist.name,
                                subtitle:
                                    '${playlist.trackCount} tracks · ${DurationFormatter.formatTotalLabel(playlist.totalDuration)}',
                                onTap: () => context.push(
                                  AppRoutes.playlistDetailPath(playlist.id),
                                ),
                              ),
                            ),
                          ),
                      const SizedBox(height: AppSpacing.s24),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LibrarySummaryCard extends StatelessWidget {
  const _LibrarySummaryCard({
    required this.icon,
    required this.title,
    required this.countLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String countLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return Material(
      color: colors.surface,
      borderRadius: AppRadius.mdRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdRadius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Row(
            children: [
              Container(
                width: AppSpacing.s40,
                height: AppSpacing.s40,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: AppRadius.smRadius,
                ),
                child: Icon(icon, size: 20, color: colors.iconPrimary),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      countLabel,
                      style: AppTypography.duration.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaylistShortcutCard extends StatelessWidget {
  const _PlaylistShortcutCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isFavorites = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isFavorites;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return Material(
      color: colors.surface,
      borderRadius: AppRadius.mdRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdRadius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Row(
            children: [
              Container(
                width: AppSpacing.s48,
                height: AppSpacing.s48,
                decoration: BoxDecoration(
                  color: isFavorites ? colors.accentCoral.withValues(alpha: 0.14) : colors.surfaceSubtle,
                  borderRadius: AppRadius.smRadius,
                ),
                child: Icon(
                  isFavorites
                      ? Icons.favorite_border_rounded
                      : Icons.queue_music_rounded,
                  color: isFavorites ? colors.accentCoral : colors.iconPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTypography.duration.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.iconSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
