abstract final class AppRoutes {
  static const String home = '/';
  static const String library = '/library';
  static const String playlists = '/playlists';
  static const String settings = '/settings';
  static const String appearance = '/settings/appearance';
  static const String sleepTimer = '/sleep-timer';
  static const String search = '/search';
  static const String favorites = '/favorites';
  static const String createPlaylist = '/playlists/new';
  static const String nowPlaying = '/now-playing';
  static const String queue = '/queue';

  static const String albumDetailPattern = '/albums/:albumId';
  static const String artistDetailPattern = '/artists/:artistId';
  static const String folderDetailPattern = '/folders/:path';
  static const String playlistDetailPattern = '/playlists/:playlistId';

  static String albumDetailPath(String albumId) =>
      '/albums/${Uri.encodeComponent(albumId)}';

  static String artistDetailPath(String artistId) =>
      '/artists/${Uri.encodeComponent(artistId)}';

  static String folderDetailPath(String relativePath) =>
      '/folders/${Uri.encodeComponent(relativePath)}';

  static String playlistDetailPath(int playlistId) => '/playlists/$playlistId';
}
