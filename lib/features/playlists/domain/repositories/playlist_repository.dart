import 'package:melora/shared/domain/entities/playlist_and_permission.dart';
import 'package:melora/shared/domain/entities/track.dart';

abstract interface class PlaylistRepository {
  Future<List<Playlist>> getPlaylists();

  Future<int> createPlaylist({
    required String name,
    required List<Track> tracks,
  });

  Future<void> renamePlaylist({
    required int playlistId,
    required String name,
  });

  Future<void> deletePlaylist(int playlistId);

  Future<void> addTracks({
    required int playlistId,
    required List<Track> tracks,
  });

  Future<void> removeTrack({
    required int playlistId,
    required String trackId,
  });

  Future<void> reorderTracks({
    required int playlistId,
    required List<String> orderedTrackIds,
  });
}
