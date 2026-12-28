import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melora/app/router/app_routes.dart';
import 'package:melora/core/design_system/radius/app_radius.dart';
import 'package:melora/core/design_system/spacing/app_spacing.dart';
import 'package:melora/core/design_system/theme/melora_theme_extension.dart';
import 'package:melora/core/design_system/typography/app_typography.dart';
import 'package:melora/core/design_system/widgets/artwork_widget.dart';
import 'package:melora/core/design_system/widgets/state_widgets.dart';
import 'package:melora/core/design_system/widgets/track_tile.dart';
import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/features/library/presentation/bloc/library_bloc.dart';
import 'package:melora/features/player/presentation/bloc/player_bloc.dart';
import 'package:melora/features/search/presentation/bloc/search_cubit.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.libraryRepository});

  final LibraryRepository libraryRepository;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSearch(BuildContext context, String query) {
    final lib = context.read<LibraryBloc>().state;
    context.read<SearchCubit>().search(
          query: query,
          allTracks: lib.tracks,
          allAlbums: lib.albums,
          allArtists: lib.artists,
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.meloraColors;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (value) => _runSearch(context, value),
          decoration: InputDecoration(
            hintText: 'Search songs, albums, artists...',
            fillColor: colors.surfaceSubtle,
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _controller.clear();
                      context.read<SearchCubit>().clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
        ),
      ),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          if (!state.hasQuery) {
            return const EmptyStateWidget(
              icon: Icons.search_rounded,
              title: 'Search local music',
              message: 'Find songs, albums, and artists stored on your device.',
            );
          }

          if (!state.hasResults) {
            return EmptyStateWidget(
              icon: Icons.search_off_rounded,
              title: 'No matching results',
              message: 'Nothing in your local library matched "${state.query}".',
              primaryActionLabel: 'Clear search',
              onPrimaryAction: () {
                _controller.clear();
                context.read<SearchCubit>().clear();
                setState(() {});
              },
            );
          }

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.s20),
            children: [
              if (state.tracks.isNotEmpty) ...[
                Text(
                  'Songs',
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Material(
                  color: colors.surface,
                  borderRadius: AppRadius.mdRadius,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: List.generate(state.tracks.length, (i) {
                      final track = state.tracks[i];
                      return TrackTile(
                        title: track.title,
                        artist: track.artist,
                        duration: track.duration,
                        contentUri: track.contentUri,
                        artworkLoader: widget.libraryRepository.loadArtwork,
                        showDivider: i < state.tracks.length - 1,
                        onTap: () => context.read<PlayerBloc>().add(
                              PlayerPlayTrackRequested(
                                track,
                                queue: state.tracks,
                              ),
                            ),
                      );
                    }),
                  ),
                ),
              ],
              if (state.albums.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s20),
                Text(
                  'Albums',
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Material(
                  color: colors.surface,
                  borderRadius: AppRadius.mdRadius,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: state.albums
                        .map(
                          (album) => ListTile(
                            leading: ArtworkWidget(
                              contentUri: album.artworkContentUri,
                              size: AppSpacing.trackArtworkSize,
                              loader: widget.libraryRepository.loadArtwork,
                              placeholderIcon: Icons.album_outlined,
                            ),
                            title: Text(album.title),
                            subtitle: Text(album.artist),
                            onTap: () =>
                                context.push(AppRoutes.albumDetailPath(album.id)),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              if (state.artists.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s20),
                Text(
                  'Artists',
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Material(
                  color: colors.surface,
                  borderRadius: AppRadius.mdRadius,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: state.artists
                        .map(
                          (artist) => ListTile(
                            leading: ArtworkWidget(
                              contentUri: artist.artworkContentUri,
                              size: AppSpacing.trackArtworkSize,
                              borderRadius: AppRadius.pillRadius,
                              loader: widget.libraryRepository.loadArtwork,
                              placeholderIcon: Icons.person_outline_rounded,
                            ),
                            title: Text(artist.name),
                            subtitle: Text('${artist.trackCount} tracks'),
                            onTap: () => context
                                .push(AppRoutes.artistDetailPath(artist.id)),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
