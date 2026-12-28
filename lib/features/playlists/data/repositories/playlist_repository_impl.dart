import 'package:melora/features/playlists/data/datasources/playlist_local_datasource.dart';
import 'package:melora/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:melora/shared/domain/entities/playlist_and_permission.dart';
import 'package:melora/shared/domain/entities/track.dart';

class PlaylistRepositoryImpl implements PlaylistRepository {
  const PlaylistRepositoryImpl({required PlaylistLocalDataSource dataSource})
      : _dataSource = dataSource;

  final PlaylistLocalDataSource _dataSource;

  @override
  Future<List<Playlist>> getPlaylists() => _dataSource.fetchAllPlaylists();

  @override
  Future<int> createPlaylist({
    required String name,
    required List<Track> tracks,
  }) {
    return _dataSource.createPlaylist(name: name, tracks: tracks);
  }

  @override
  Future<void> renamePlaylist({
    required int playlistId,
    required String name,
  }) {
    return _dataSource.renamePlaylist(playlistId: playlistId, name: name);
  }

  @override
  Future<void> deletePlaylist(int playlistId) =>
      _dataSource.deletePlaylist(playlistId);

  @override
  Future<void> addTracks({
    required int playlistId,
    required List<Track> tracks,
  }) {
    return _dataSource.addTracksToPlaylist(
      playlistId: playlistId,
      tracks: tracks,
    );
  }

  @override
  Future<void> removeTrack({
    required int playlistId,
    required String trackId,
  }) {
    return _dataSource.removeTrackFromPlaylist(
      playlistId: playlistId,
      trackId: trackId,
    );
  }

  @override
  Future<void> reorderTracks({
    required int playlistId,
    required List<String> orderedTrackIds,
  }) {
    return _dataSource.reorderTracks(
      playlistId: playlistId,
      orderedTrackIds: orderedTrackIds,
    );
  }
}
