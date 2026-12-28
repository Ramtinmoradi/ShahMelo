import 'dart:typed_data';

import 'package:melora/features/library/domain/entities/scan_progress.dart';
import 'package:melora/shared/domain/entities/library_collections.dart';
import 'package:melora/shared/domain/entities/library_snapshot.dart';
import 'package:melora/shared/domain/entities/playlist_and_permission.dart';
import 'package:melora/shared/domain/entities/track.dart';

enum LibrarySortOption {
  titleAsc,
  artistAsc,
  albumAsc,
  recentlyAdded,
  durationDesc,
}

abstract interface class LibraryRepository {
  Future<AudioPermissionStatus> checkAudioPermission();
  Future<AudioPermissionStatus> requestAudioPermission();
  Future<bool> openAppSettings();
  Future<List<Track>> scanLocalAudio();
  Future<LibrarySnapshot> buildSnapshot(
    List<Track> tracks,
    LibrarySortOption sort,
  );
  Stream<ScanProgress> watchScanProgress();
  Future<Uint8List?> loadArtwork(
    String contentUri, {
    String? artworkUri,
  });
  Future<bool> isTrackReadable(String contentUri);
  Future<void> recordRecentlyPlayed(String trackId);
  Future<List<String>> getRecentlyPlayedIds({int limit = 12});

  List<Album> groupAlbums(List<Track> tracks);
  List<Artist> groupArtists(List<Track> tracks);
  List<AudioFolder> groupFolders(List<Track> tracks);
  Future<List<Track>> sortTracks(List<Track> tracks, LibrarySortOption sort);
}
