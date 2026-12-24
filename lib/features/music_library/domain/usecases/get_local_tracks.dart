import '../entities/track.dart';
import '../repositories/music_library_repository.dart';

class GetLocalTracks {
  const GetLocalTracks(this.repository);

  final MusicLibraryRepository repository;

  Future<List<Track>> call() => repository.getLocalTracks();
}
