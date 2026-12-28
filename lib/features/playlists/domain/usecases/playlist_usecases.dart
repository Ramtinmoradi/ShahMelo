import 'package:melora/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:melora/shared/domain/entities/playlist_and_permission.dart';
import 'package:melora/shared/domain/entities/track.dart';

class GetPlaylistsUseCase {
  const GetPlaylistsUseCase(this._repository);

  final PlaylistRepository _repository;

  Future<List<Playlist>> call() => _repository.getPlaylists();
}

class CreatePlaylistUseCase {
  const CreatePlaylistUseCase(this._repository);

  final PlaylistRepository _repository;

  Future<int> call({
    required String name,
    required List<Track> tracks,
  }) {
    return _repository.createPlaylist(name: name, tracks: tracks);
  }
}

class RenamePlaylistUseCase {
  const RenamePlaylistUseCase(this._repository);

  final PlaylistRepository _repository;

  Future<void> call({
    required int playlistId,
    required String name,
  }) {
    return _repository.renamePlaylist(playlistId: playlistId, name: name);
  }
}

class DeletePlaylistUseCase {
  const DeletePlaylistUseCase(this._repository);

  final PlaylistRepository _repository;

  Future<void> call(int playlistId) => _repository.deletePlaylist(playlistId);
}

class AddTracksToPlaylistUseCase {
  const AddTracksToPlaylistUseCase(this._repository);

  final PlaylistRepository _repository;

  Future<void> call({
    required int playlistId,
    required List<Track> tracks,
  }) {
    return _repository.addTracks(playlistId: playlistId, tracks: tracks);
  }
}

class RemovePlaylistTrackUseCase {
  const RemovePlaylistTrackUseCase(this._repository);

  final PlaylistRepository _repository;

  Future<void> call({
    required int playlistId,
    required String trackId,
  }) {
    return _repository.removeTrack(playlistId: playlistId, trackId: trackId);
  }
}

class ReorderPlaylistTracksUseCase {
  const ReorderPlaylistTracksUseCase(this._repository);

  final PlaylistRepository _repository;

  Future<void> call({
    required int playlistId,
    required List<String> orderedTrackIds,
  }) {
    return _repository.reorderTracks(
      playlistId: playlistId,
      orderedTrackIds: orderedTrackIds,
    );
  }
}
