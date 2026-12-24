import '../../domain/entities/track.dart';
import '../../domain/repositories/music_library_repository.dart';
import '../datasources/media_store_data_source.dart';
import '../models/media_store_track_model.dart';

class MusicLibraryRepositoryImpl implements MusicLibraryRepository {
  const MusicLibraryRepositoryImpl(this.dataSource);

  final MediaStoreDataSource dataSource;

  @override
  Future<List<Track>> getLocalTracks() async {
    final tracks = (await dataSource.queryAudioTracks())
        .map(MediaStoreTrackModel.fromMap)
        .map((model) => model.toEntity())
        .where((track) => track.contentUri.isNotEmpty && track.durationMs > 0)
        .toList();
    tracks.sort(
      (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    );
    return tracks;
  }
}
