import 'package:audio_service/audio_service.dart';
import 'package:get_it/get_it.dart';

import '../../features/music_library/data/datasources/media_store_data_source.dart';
import '../../features/playback/data/audio_player_handler.dart';
import '../../features/playback/data/playback_repository_impl.dart';
import '../../features/playback/domain/playback_repository.dart';
import '../../features/music_library/data/repositories/music_library_repository_impl.dart';
import '../../features/music_library/domain/repositories/music_library_repository.dart';
import '../../features/music_library/domain/usecases/get_local_tracks.dart';

final getIt = GetIt.instance;

void configureDependencies({AudioHandler? audioHandler}) {
  if (!getIt.isRegistered<String>(instanceName: 'appName')) {
    getIt.registerSingleton<String>('Melora', instanceName: 'appName');
  }
  if (!getIt.isRegistered<AudioHandler>()) {
    getIt.registerSingleton<AudioHandler>(audioHandler ?? MeloraAudioHandler());
  }
  if (!getIt.isRegistered<PlaybackRepository>()) {
    getIt.registerLazySingleton<PlaybackRepository>(
      () => PlaybackRepositoryImpl(getIt<AudioHandler>() as MeloraAudioHandler),
    );
  }
  if (!getIt.isRegistered<MediaStoreDataSource>()) {
    getIt.registerLazySingleton<MediaStoreDataSource>(MediaStoreDataSource.new);
    getIt.registerLazySingleton<MusicLibraryRepository>(
      () => MusicLibraryRepositoryImpl(getIt()),
    );
    getIt.registerLazySingleton<GetLocalTracks>(() => GetLocalTracks(getIt()));
  }
}
