import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/track_artwork.dart';
import '../../domain/entities/track.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/library_section.dart';
import '../widgets/mini_player.dart';
import '../widgets/section_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedTab = 0;

  final _recentTracks = const [
    Track(
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      duration: '03:20',
      artwork: 'assets/artwork/artwork_0.jpeg',
    ),
    Track(
      title: 'Levitating',
      artist: 'Dua Lipa',
      duration: '03:23',
      artwork: 'assets/artwork/artwork_0.jpeg',
    ),
    Track(
      title: 'Midnight City',
      artist: 'M83',
      duration: '04:03',
      artwork: 'assets/artwork/artwork_0.jpeg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xl,
                      AppSpacing.md,
                    ),
                    sliver: SliverToBoxAdapter(child: _header(context)),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        _sectionTitle('Recently played', 'See all'),
                        const SizedBox(height: AppSpacing.md),
                        _recentGrid(context),
                        const SizedBox(height: AppSpacing.xxxl),
                        const SectionHeader(title: 'Your library'),
                        const SizedBox(height: AppSpacing.md),
                        const LibrarySection(),
                        const SizedBox(height: AppSpacing.xxxl),
                        const SectionHeader(
                          title: 'Your playlists',
                          action: 'Manage',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _playlistTile(
                          context,
                          Icons.favorite_border,
                          'Favorites',
                          '14 tracks · 51 min',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _playlistTile(
                          context,
                          Icons.album_outlined,
                          'Late Night Drive',
                          '18 tracks · 1 hr 04 min',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const MiniPlayer(),
                        const SizedBox(height: AppSpacing.lg),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            BottomNavigation(
              selectedIndex: _selectedTab,
              onSelected: (index) {
                if (index == 1) {
                  context.push('/library');
                } else {
                  setState(() => _selectedTab = index);
                }
              },
            ),
          ],
        ),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        _MeloraMark(color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: AppSpacing.md),
        Text('Melora', style: Theme.of(context).textTheme.headlineLarge),
        const Spacer(),
        AppIconButton(
          icon: Icons.search,
          tooltip: 'Search local music',
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _sectionTitle(String title, String action) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
        Text(
          action,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: .6),
          ),
        ),
      ],
    );
  }

  Widget _recentGrid(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < _recentTracks.length; index++) ...[
          Expanded(child: _recentTrack(context, _recentTracks[index])),
          if (index != _recentTracks.length - 1)
            const SizedBox(width: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _recentTrack(BuildContext context, Track track) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: TrackArtwork(asset: track.artwork, size: double.infinity),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
        Text(
          track.artist,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: .6),
          ),
        ),
      ],
    );
  }

  Widget _playlistTile(
    BuildContext context,
    IconData icon,
    String title,
    String metadata,
  ) {
    final theme = Theme.of(context);
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Icon(icon, color: theme.colorScheme.onPrimary, size: 25),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                Text(
                  metadata,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: .6),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: theme.colorScheme.onSurface.withValues(alpha: .6),
          ),
        ],
      ),
    );
  }
}

class _MeloraMark extends StatelessWidget {
  const _MeloraMark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [_bar(6), _bar(14), _bar(18), _bar(10)],
      ),
    );
  }

  Widget _bar(double height) => Container(
    width: 2.5,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}
