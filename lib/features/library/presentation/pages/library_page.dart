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
import 'package:shahmelo/core/design_system/widgets/track_tile.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/library/presentation/widgets/library_state_views.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/player/presentation/widgets/track_options_sheet.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({
    super.key,
    required this.libraryRepository,
    this.initialTab = 0,
  });

  final LibraryRepository libraryRepository;
  final int initialTab;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  late int _selectedTab;
  static const List<String> _tabs = ['Songs', 'Albums', 'Artists', 'Folders'];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, _tabs.length - 1);
  }

  @override
  void didUpdateWidget(covariant LibraryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _selectedTab = widget.initialTab.clamp(0, _tabs.length - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LibraryBloc, LibraryState>(
          builder: (context, state) {
            if (state.status != LibraryStatus.loaded) {
              return LibraryStateView(state: state);
            }

            final currentTrackId = context.select<PlayerBloc, String?>(
              (bloc) => bloc.state.currentTrack?.id,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s20,
                    AppSpacing.s12,
                    AppSpacing.s12,
                    AppSpacing.s8,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Library',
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s20,
                  ),
                  child: Row(
                    children: List.generate(_tabs.length, (index) {
                      final selected = index == _selectedTab;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.s8),
                        child: ChoiceChip(
                          label: Text(_tabs[index]),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _selectedTab = index),
                          backgroundColor: colors.surfaceSubtle,
                          selectedColor: colors.primary,
                          labelStyle: AppTypography.bodyMedium.copyWith(
                            color: selected
                                ? colors.onPrimary
                                : colors.textPrimary,
                          ),
                          shape: const StadiumBorder(),
                          side: BorderSide.none,
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Expanded(
                  child: switch (_selectedTab) {
                    0 => _SongsTab(
                      state: state,
                      currentTrackId: currentTrackId,
                      libraryRepository: widget.libraryRepository,
                    ),
                    1 => _AlbumsTab(
                      state: state,
                      libraryRepository: widget.libraryRepository,
                    ),
                    2 => _ArtistsTab(
                      state: state,
                      libraryRepository: widget.libraryRepository,
                    ),
                    _ => _FoldersTab(state: state),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SongsTab extends StatelessWidget {
  const _SongsTab({
    required this.state,
    required this.currentTrackId,
    required this.libraryRepository,
  });

  final LibraryState state;
  final String? currentTrackId;
  final LibraryRepository libraryRepository;

  String _sortLabel(LibrarySortOption option) => switch (option) {
    LibrarySortOption.titleAsc => 'Title A–Z',
    LibrarySortOption.artistAsc => 'Artist',
    LibrarySortOption.albumAsc => 'Album',
    LibrarySortOption.recentlyAdded => 'Recent',
    LibrarySortOption.durationDesc => 'Duration',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s4,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${state.tracks.length} local songs',
                style: AppTypography.labelMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              PopupMenuButton<LibrarySortOption>(
                initialValue: state.sortOption,
                onSelected: (option) =>
                    context.read<LibraryBloc>().add(LibrarySortChanged(option)),
                itemBuilder: (context) => LibrarySortOption.values
                    .map(
                      (option) => PopupMenuItem<LibrarySortOption>(
                        value: option,
                        child: Text(_sortLabel(option)),
                      ),
                    )
                    .toList(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sort_rounded,
                      size: 16,
                      color: colors.iconPrimary,
                    ),
                    const SizedBox(width: AppSpacing.s4),
                    Text(
                      _sortLabel(state.sortOption),
                      style: AppTypography.labelMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Material(
              color: colors.surface,
              borderRadius: AppRadius.mdRadius,
              clipBehavior: Clip.antiAlias,
              child: ListView.builder(
                itemCount: state.tracks.length,
                scrollCacheExtent: const ScrollCacheExtent.pixels(160),
                itemBuilder: (context, index) {
                  final track = state.tracks[index];
                  return TrackTile(
                    title: track.title,
                    artist: track.artist,
                    duration: track.duration,
                    contentUri: track.contentUri,
                    artworkUri: track.artworkUri,
                    artworkCacheKey: track.artworkCacheKey,
                    artworkLoader: libraryRepository.loadArtwork,
                    isPlaying: track.id == currentTrackId,
                    showDivider: index < state.tracks.length - 1,
                    onTap: () => context.read<PlayerBloc>().add(
                      PlayerPlayTrackRequested(track, queue: state.tracks),
                    ),
                    onMorePressed: () =>
                        showTrackOptionsSheet(context: context, track: track),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AlbumsTab extends StatelessWidget {
  const _AlbumsTab({required this.state, required this.libraryRepository});

  final LibraryState state;
  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s4,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.s16,
        crossAxisSpacing: AppSpacing.s12,
        childAspectRatio: 0.78,
      ),
      itemCount: state.albums.length,
      itemBuilder: (context, index) {
        final album = state.albums[index];
        return GestureDetector(
          onTap: () => context.push(AppRoutes.albumDetailPath(album.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: LayoutBuilder(
                  builder: (ctx, c) => ArtworkWidget(
                    contentUri: album.artworkContentUri,
                    artworkUri: album.artworkUri,
                    cacheKey: album.artworkCacheKey,
                    size: c.maxWidth,
                    borderRadius: AppRadius.mdRadius,
                    loader: libraryRepository.loadArtwork,
                    placeholderIcon: Icons.album_outlined,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                album.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              Text(
                '${album.artist} · ${album.trackCount} tracks',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArtistsTab extends StatelessWidget {
  const _ArtistsTab({required this.state, required this.libraryRepository});

  final LibraryState state;
  final LibraryRepository libraryRepository;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Material(
        color: colors.surface,
        borderRadius: AppRadius.mdRadius,
        clipBehavior: Clip.antiAlias,
        child: ListView.separated(
          itemCount: state.artists.length,
          separatorBuilder: (_, __) =>
              Divider(color: colors.divider, height: 1),
          itemBuilder: (context, index) {
            final artist = state.artists[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s4,
              ),
              leading: ArtworkWidget(
                contentUri: artist.artworkContentUri,
                artworkUri: artist.artworkUri,
                cacheKey: artist.artworkCacheKey,
                size: AppSpacing.trackArtworkSize,
                borderRadius: AppRadius.pillRadius,
                loader: libraryRepository.loadArtwork,
                placeholderIcon: Icons.person_outline_rounded,
              ),
              title: Text(
                artist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              subtitle: Text(
                '${artist.albumCount} albums · ${artist.trackCount} tracks',
                style: AppTypography.labelMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colors.iconSecondary,
              ),
              onTap: () => context.push(AppRoutes.artistDetailPath(artist.id)),
            );
          },
        ),
      ),
    );
  }
}

class _FoldersTab extends StatelessWidget {
  const _FoldersTab({required this.state});

  final LibraryState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Material(
        color: colors.surface,
        borderRadius: AppRadius.mdRadius,
        clipBehavior: Clip.antiAlias,
        child: ListView.separated(
          itemCount: state.folders.length,
          separatorBuilder: (_, __) =>
              Divider(color: colors.divider, height: 1),
          itemBuilder: (context, index) {
            final folder = state.folders[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s4,
              ),
              leading: Container(
                width: AppSpacing.trackArtworkSize,
                height: AppSpacing.trackArtworkSize,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: AppRadius.smRadius,
                ),
                child: Icon(Icons.folder_outlined, color: colors.iconPrimary),
              ),
              title: Text(
                folder.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              subtitle: Text(
                '${folder.relativePath} · ${folder.trackCount} tracks',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colors.iconSecondary,
              ),
              onTap: () =>
                  context.push(AppRoutes.folderDetailPath(folder.relativePath)),
            );
          },
        ),
      ),
    );
  }
}
