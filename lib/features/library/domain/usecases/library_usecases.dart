import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/shared/domain/entities/library_snapshot.dart';
import 'package:shahmelo/shared/domain/entities/playlist_and_permission.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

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

  Future<LibrarySnapshot> call(
    List<Track> tracks, {
    required LibrarySortOption sortOption,
  }) {
    return _repository.buildSnapshot(tracks, sortOption);
  }
}
