import 'package:shahmelo/core/design_system/colors/app_colors.dart';

import 'service_locator_imports.dart';

final GetIt sl = GetIt.instance;

Future<void> init() async {
  _injectCore();
  _injectLibrary();
  await _injectPlayer();
  _injectPlaylists();
  _injectFavorites();
  _injectSettings();
  _injectSleepTimer();
  _injectSearch();
}

void _injectCore() {
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton<MediaStorePlatformAdapter>(
    () => MediaStorePlatformAdapter(),
  );
}

Future<void> _injectPlayer() async {
  final handler = await AudioService.init<ShahmeloAudioHandler>(
    builder: () =>
        ShahmeloAudioHandler(artworkLoader: sl<LibraryRepository>().loadArtwork),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.ramtinmoradiii.shahmelo.channel.audio',
      androidNotificationChannelName: 'Shahmelo Playback',
      androidNotificationChannelDescription:
          'Local offline music playback controls',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      notificationColor: AppColors.mono850,
      artDownscaleWidth: 512,
      artDownscaleHeight: 512,
    ),
  );
  sl.registerSingleton<ShahmeloAudioHandler>(handler);

  sl.registerLazySingleton<PlayerRepository>(
    () => PlayerRepositoryImpl(audioHandler: sl<ShahmeloAudioHandler>()),
  );
  sl.registerLazySingleton<PlayQueueUseCase>(
    () => PlayQueueUseCase(sl<PlayerRepository>()),
  );
  sl.registerLazySingleton<PlayTrackUseCase>(
    () => PlayTrackUseCase(sl<PlayerRepository>()),
  );
  sl.registerFactory<PlayerBloc>(
    () => PlayerBloc(
      repository: sl<PlayerRepository>(),
      playTrack: sl<PlayTrackUseCase>(),
      playQueue: sl<PlayQueueUseCase>(),
      onTrackStarted: (trackId) =>
          sl<LibraryRepository>().recordRecentlyPlayed(trackId),
    ),
  );
}

void _injectLibrary() {
  sl.registerLazySingleton<MediaStoreDataSource>(
    () => MediaStoreDataSource(
      platformAdapter: sl<MediaStorePlatformAdapter>(),
      database: sl<AppDatabase>(),
    ),
  );
  sl.registerLazySingleton<LibraryRepository>(
    () => LibraryRepositoryImpl(dataSource: sl<MediaStoreDataSource>()),
  );

  sl.registerLazySingleton<CheckAudioPermissionUseCase>(
    () => CheckAudioPermissionUseCase(sl<LibraryRepository>()),
  );
  sl.registerLazySingleton<RequestAudioPermissionUseCase>(
    () => RequestAudioPermissionUseCase(sl<LibraryRepository>()),
  );
  sl.registerLazySingleton<OpenAppSettingsUseCase>(
    () => OpenAppSettingsUseCase(sl<LibraryRepository>()),
  );
  sl.registerLazySingleton<ScanLocalAudioUseCase>(
    () => ScanLocalAudioUseCase(sl<LibraryRepository>()),
  );
  sl.registerLazySingleton<GroupLibraryCollectionsUseCase>(
    () => GroupLibraryCollectionsUseCase(sl<LibraryRepository>()),
  );
  sl.registerFactory<LibraryBloc>(
    () => LibraryBloc(
      checkPermission: sl<CheckAudioPermissionUseCase>(),
      requestPermission: sl<RequestAudioPermissionUseCase>(),
      openAppSettings: sl<OpenAppSettingsUseCase>(),
      scanLocalAudio: sl<ScanLocalAudioUseCase>(),
      groupCollections: sl<GroupLibraryCollectionsUseCase>(),
      libraryRepository: sl<LibraryRepository>(),
    ),
  );
}

void _injectPlaylists() {
  sl.registerLazySingleton<PlaylistLocalDataSource>(
    () => PlaylistLocalDataSource(database: sl<AppDatabase>()),
  );
  sl.registerLazySingleton<PlaylistRepository>(
    () => PlaylistRepositoryImpl(dataSource: sl<PlaylistLocalDataSource>()),
  );
  sl.registerLazySingleton<GetPlaylistsUseCase>(
    () => GetPlaylistsUseCase(sl<PlaylistRepository>()),
  );
  sl.registerLazySingleton<CreatePlaylistUseCase>(
    () => CreatePlaylistUseCase(sl<PlaylistRepository>()),
  );
  sl.registerLazySingleton<RenamePlaylistUseCase>(
    () => RenamePlaylistUseCase(sl<PlaylistRepository>()),
  );
  sl.registerLazySingleton<DeletePlaylistUseCase>(
    () => DeletePlaylistUseCase(sl<PlaylistRepository>()),
  );
  sl.registerLazySingleton<AddTracksToPlaylistUseCase>(
    () => AddTracksToPlaylistUseCase(sl<PlaylistRepository>()),
  );
  sl.registerLazySingleton<RemovePlaylistTrackUseCase>(
    () => RemovePlaylistTrackUseCase(sl<PlaylistRepository>()),
  );
  sl.registerLazySingleton<ReorderPlaylistTracksUseCase>(
    () => ReorderPlaylistTracksUseCase(sl<PlaylistRepository>()),
  );
  sl.registerFactory<PlaylistBloc>(
    () => PlaylistBloc(
      getPlaylists: sl<GetPlaylistsUseCase>(),
      createPlaylist: sl<CreatePlaylistUseCase>(),
      renamePlaylist: sl<RenamePlaylistUseCase>(),
      deletePlaylist: sl<DeletePlaylistUseCase>(),
      addTracksToPlaylist: sl<AddTracksToPlaylistUseCase>(),
      removePlaylistTrack: sl<RemovePlaylistTrackUseCase>(),
      reorderPlaylistTracks: sl<ReorderPlaylistTracksUseCase>(),
    ),
  );
}

void _injectFavorites() {
  sl.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(database: sl<AppDatabase>()),
  );
  sl.registerLazySingleton<GetFavoriteIdsUseCase>(
    () => GetFavoriteIdsUseCase(sl<FavoritesRepository>()),
  );
  sl.registerLazySingleton<ToggleFavoriteUseCase>(
    () => ToggleFavoriteUseCase(sl<FavoritesRepository>()),
  );
  sl.registerFactory<FavoritesCubit>(
    () => FavoritesCubit(
      getFavoriteIds: sl<GetFavoriteIdsUseCase>(),
      toggleFavorite: sl<ToggleFavoriteUseCase>(),
    ),
  );
}

void _injectSettings() {
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(database: sl<AppDatabase>()),
  );
  sl.registerLazySingleton<LoadSettingsUseCase>(
    () => LoadSettingsUseCase(sl<SettingsRepository>()),
  );
  sl.registerLazySingleton<SaveThemeModeUseCase>(
    () => SaveThemeModeUseCase(sl<SettingsRepository>()),
  );
  sl.registerLazySingleton<SaveGaplessPlaybackUseCase>(
    () => SaveGaplessPlaybackUseCase(sl<SettingsRepository>()),
  );
  sl.registerFactory<SettingsCubit>(
    () => SettingsCubit(
      loadSettings: sl<LoadSettingsUseCase>(),
      saveThemeMode: sl<SaveThemeModeUseCase>(),
      saveGaplessPlayback: sl<SaveGaplessPlaybackUseCase>(),
    ),
  );
}

void _injectSleepTimer() {
  sl.registerFactory<SleepTimerCubit>(
    () => SleepTimerCubit(playerRepository: sl<PlayerRepository>()),
  );
}

void _injectSearch() {
  sl.registerFactory<SearchCubit>(SearchCubit.new);
}
