import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/shared/domain/entities/library_collections.dart';
import 'package:melora/shared/domain/entities/playlist_and_permission.dart';
import 'package:melora/shared/domain/entities/track.dart';

class ScanLocalAudioUseCase {
  const ScanLocalAudioUseCase(this._repository);

  final LibraryRepository _repository;

  Future<List<Track>> call() => _repository.scanLocalAudio();
}

class CheckAudioPermissionUseCase {
  const CheckAudioPermissionUseCase(this._repository);

  final LibraryRepository _repository;

  Future<AudioPermissionStatus> call() => _repository.checkAudioPermission();
}

class RequestAudioPermissionUseCase {
  const RequestAudioPermissionUseCase(this._repository);

  final LibraryRepository _repository;

  Future<AudioPermissionStatus> call() => _repository.requestAudioPermission();
}

class OpenAppSettingsUseCase {
  const OpenAppSettingsUseCase(this._repository);

  final LibraryRepository _repository;

  Future<bool> call() => _repository.openAppSettings();
}

class GroupLibraryCollectionsUseCase {
  const GroupLibraryCollectionsUseCase(this._repository);

  final LibraryRepository _repository;

  ({List<Album> albums, List<Artist> artists, List<AudioFolder> folders}) call(
    List<Track> tracks,
  ) {
    return (
      albums: _repository.groupAlbums(tracks),
      artists: _repository.groupArtists(tracks),
      folders: _repository.groupFolders(tracks),
    );
  }
}
