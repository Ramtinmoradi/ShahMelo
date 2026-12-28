import 'package:audio_service/audio_service.dart';
import 'package:get_it/get_it.dart';
import 'package:melora/core/database/app_database.dart';
import 'package:melora/core/platform/media_store_platform_adapter.dart';
import 'package:melora/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:melora/features/library/data/datasources/media_store_datasource.dart';
import 'package:melora/features/library/data/repositories/library_repository_impl.dart';
import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/features/library/domain/usecases/library_usecases.dart';
import 'package:melora/features/library/presentation/bloc/library_bloc.dart';
import 'package:melora/features/player/data/repositories/player_repository_impl.dart';
import 'package:melora/features/player/data/services/melora_audio_handler.dart';
import 'package:melora/features/player/domain/repositories/player_repository.dart';
import 'package:melora/features/player/domain/usecases/player_usecases.dart';
import 'package:melora/features/player/presentation/bloc/player_bloc.dart';
import 'package:melora/features/playlists/data/datasources/playlist_local_datasource.dart';
import 'package:melora/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:melora/features/search/presentation/bloc/search_cubit.dart';
import 'package:melora/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:melora/features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // Core infrastructure
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton<MediaStorePlatformAdapter>(() => MediaStorePlatformAdapter());

  // Audio Service & single authoritative AudioPlayer
  final audioHandler = await AudioService.init<MeloraAudioHandler>(
    builder: () => MeloraAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.ramtinmoradiii.melora.channel.audio',
      androidNotificationChannelName: 'Melora Playback',
      androidNotificationChannelDescription: 'Local offline music playback controls',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );
  sl.registerSingleton<MeloraAudioHandler>(audioHandler);

  // Data sources
  sl.registerLazySingleton<MediaStoreDataSource>(
    () => MediaStoreDataSource(
      platformAdapter: sl<MediaStorePlatformAdapter>(),
      database: sl<AppDatabase>(),
    ),
  );
  sl.registerLazySingleton<PlaylistLocalDataSource>(
    () => PlaylistLocalDataSource(database: sl<AppDatabase>()),
  );

  // Repositories
  sl.registerLazySingleton<LibraryRepository>(
    () => LibraryRepositoryImpl(dataSource: sl<MediaStoreDataSource>()),
  );
  sl.registerLazySingleton<PlayerRepository>(
    () => PlayerRepositoryImpl(audioHandler: sl<MeloraAudioHandler>()),
  );

  // Use cases
  sl.registerLazySingleton(() => CheckAudioPermissionUseCase(sl()));
  sl.registerLazySingleton(() => RequestAudioPermissionUseCase(sl()));
  sl.registerLazySingleton(() => OpenAppSettingsUseCase(sl()));
  sl.registerLazySingleton(() => ScanLocalAudioUseCase(sl()));
  sl.registerLazySingleton(() => GroupLibraryCollectionsUseCase(sl()));
  sl.registerLazySingleton(() => PlayQueueUseCase(sl()));
  sl.registerLazySingleton(() => PlayTrackUseCase(sl()));

  // State managers
  sl.registerFactory<LibraryBloc>(
    () => LibraryBloc(
      checkPermission: sl(),
      requestPermission: sl(),
      openAppSettings: sl(),
      scanLocalAudio: sl(),
      groupCollections: sl(),
      libraryRepository: sl(),
    ),
  );
  sl.registerFactory<PlayerBloc>(
    () => PlayerBloc(
      repository: sl(),
      playTrack: sl(),
      playQueue: sl(),
      onTrackStarted: (trackId) => sl<LibraryRepository>().recordRecentlyPlayed(trackId),
    ),
  );
  sl.registerFactory<PlaylistBloc>(() => PlaylistBloc(dataSource: sl()));
  sl.registerFactory<FavoritesCubit>(() => FavoritesCubit(database: sl()));
  sl.registerFactory<SettingsCubit>(() => SettingsCubit(database: sl()));
  sl.registerFactory<SleepTimerCubit>(() => SleepTimerCubit(playerRepository: sl()));
  sl.registerFactory<SearchCubit>(() => SearchCubit());
}
