import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:melora/app/router/app_routes.dart';
import 'package:melora/app/router/bottom_navigation_shell.dart';
import 'package:melora/features/albums/presentation/pages/album_detail_page.dart';
import 'package:melora/features/artists/presentation/pages/artist_detail_page.dart';
import 'package:melora/features/favorites/presentation/pages/favorites_page.dart';
import 'package:melora/features/folders/presentation/pages/folder_detail_page.dart';
import 'package:melora/features/home/presentation/pages/home_page.dart';
import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/features/library/presentation/pages/library_page.dart';
import 'package:melora/features/player/presentation/pages/now_playing_page.dart';
import 'package:melora/features/player/presentation/pages/queue_page.dart';
import 'package:melora/features/playlists/presentation/pages/create_playlist_page.dart';
import 'package:melora/features/playlists/presentation/pages/playlist_detail_page.dart';
import 'package:melora/features/playlists/presentation/pages/playlists_page.dart';
import 'package:melora/features/search/presentation/pages/search_page.dart';
import 'package:melora/features/settings/presentation/pages/appearance_settings_page.dart';
import 'package:melora/features/settings/presentation/pages/settings_page.dart';
import 'package:melora/features/sleep_timer/presentation/pages/sleep_timer_page.dart';

GoRouter createAppRouter({required LibraryRepository libraryRepository}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final shellNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.home,
    routes: [
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => BottomNavigationShell(
          libraryRepository: libraryRepository,
          child: child,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => NoTransitionPage(
              child: HomePage(libraryRepository: libraryRepository),
            ),
          ),
          GoRoute(
            path: AppRoutes.library,
            pageBuilder: (context, state) {
              final tab =
                  int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
              return NoTransitionPage(
                child: LibraryPage(
                  libraryRepository: libraryRepository,
                  initialTab: tab,
                ),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.playlists,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: PlaylistsPage()),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsPage()),
          ),
          GoRoute(
            path: AppRoutes.albumDetailPattern,
            builder: (context, state) => AlbumDetailPage(
              albumId: Uri.decodeComponent(
                state.pathParameters['albumId'] ?? '',
              ),
              libraryRepository: libraryRepository,
            ),
          ),
          GoRoute(
            path: AppRoutes.artistDetailPattern,
            builder: (context, state) => ArtistDetailPage(
              artistId: Uri.decodeComponent(
                state.pathParameters['artistId'] ?? '',
              ),
              libraryRepository: libraryRepository,
            ),
          ),
          GoRoute(
            path: AppRoutes.folderDetailPattern,
            builder: (context, state) => FolderDetailPage(
              relativePath: Uri.decodeComponent(
                state.pathParameters['path'] ?? '',
              ),
              libraryRepository: libraryRepository,
            ),
          ),
          GoRoute(
            path: AppRoutes.playlistDetailPattern,
            builder: (context, state) => PlaylistDetailPage(
              playlistId:
                  int.tryParse(state.pathParameters['playlistId'] ?? '') ?? -1,
              libraryRepository: libraryRepository,
            ),
          ),
          GoRoute(
            path: AppRoutes.favorites,
            builder: (context, state) =>
                FavoritesPage(libraryRepository: libraryRepository),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.nowPlaying,
        builder: (context, state) =>
            NowPlayingPage(libraryRepository: libraryRepository),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.queue,
        builder: (context, state) =>
            QueuePage(libraryRepository: libraryRepository),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.createPlaylist,
        builder: (context, state) =>
            CreatePlaylistPage(libraryRepository: libraryRepository),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.search,
        builder: (context, state) =>
            SearchPage(libraryRepository: libraryRepository),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.appearance,
        builder: (context, state) => const AppearanceSettingsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.sleepTimer,
        builder: (context, state) => const SleepTimerPage(),
      ),
    ],
  );
}
