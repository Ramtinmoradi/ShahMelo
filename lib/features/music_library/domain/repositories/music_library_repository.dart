import '../entities/track.dart';

abstract interface class MusicLibraryRepository {
  Future<List<Track>> getLocalTracks();
}
