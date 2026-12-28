import 'dart:isolate';
import 'dart:typed_data';

import 'package:shahmelo/core/error/exceptions.dart';
import 'package:shahmelo/core/platform/media_store_channel_contract.dart';
import 'package:shahmelo/features/library/data/datasources/media_store_datasource.dart';
import 'package:shahmelo/features/library/data/models/track_model.dart';
import 'package:shahmelo/features/library/domain/entities/scan_progress.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/shared/domain/entities/library_collections.dart';
import 'package:shahmelo/shared/domain/entities/library_snapshot.dart';
import 'package:shahmelo/shared/domain/entities/playlist_and_permission.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  const LibraryRepositoryImpl({required MediaStoreDataSource dataSource})
    : _dataSource = dataSource;

  final MediaStoreDataSource _dataSource;

  @override
  Future<AudioPermissionStatus> checkAudioPermission() async {
    final raw = await _dataSource.checkAudioPermission();
    return mapPermissionStatus(raw);
  }

  @override
  Future<AudioPermissionStatus> requestAudioPermission() async {
    final raw = await _dataSource.requestAudioPermission();
    return mapPermissionStatus(raw);
  }

  @override
  Future<bool> openAppSettings() => _dataSource.openAppSettings();

  @override
  Future<List<Track>> scanLocalAudio() async {
    final rawTracks = await _dataSource.scanLocalAudio();
    try {
      return await Isolate.run(() => _mapTrackMaps(rawTracks));
    } catch (error) {
      throw MediaScanException(
        'Unable to process local audio metadata.',
        error.runtimeType.toString(),
      );
    }
  }

  @override
  Stream<ScanProgress> watchScanProgress() {
    return _dataSource.watchScanProgress().map(
      (event) => ScanProgress(
        scannedCount: event.scannedCount,
        isScanning: event.isScanning,
      ),
    );
  }

  @override
  Future<Uint8List?> loadArtwork(String contentUri, {String? artworkUri}) =>
      _dataSource.readArtwork(contentUri, artworkUri: artworkUri);

  @override
  Future<bool> isTrackReadable(String contentUri) =>
      _dataSource.isUriReadable(contentUri);

  @override
  Future<void> recordRecentlyPlayed(String trackId) =>
      _dataSource.recordRecentlyPlayed(trackId);

  @override
  Future<List<String>> getRecentlyPlayedIds({int limit = 12}) =>
      _dataSource.fetchRecentlyPlayedIds(limit: limit);

  @override
  Future<LibrarySnapshot> buildSnapshot(
    List<Track> tracks,
    LibrarySortOption sort,
  ) {
    return Isolate.run(() => _buildLibrarySnapshot(tracks, sort));
  }

  @override
  List<Album> groupAlbums(List<Track> tracks) => _groupAlbums(tracks);

  @override
  List<Artist> groupArtists(List<Track> tracks) => _groupArtists(tracks);

  @override
  List<AudioFolder> groupFolders(List<Track> tracks) => _groupFolders(tracks);

  @override
  Future<List<Track>> sortTracks(List<Track> tracks, LibrarySortOption sort) {
    return Isolate.run(() => _sortTracks(tracks, sort));
  }

  static AudioPermissionStatus mapPermissionStatus(String raw) {
    return switch (raw) {
      MediaStoreChannelContract.statusGranted => AudioPermissionStatus.granted,
      MediaStoreChannelContract.statusDenied => AudioPermissionStatus.denied,
      MediaStoreChannelContract.statusPermanentlyDenied =>
        AudioPermissionStatus.permanentlyDenied,
      _ => AudioPermissionStatus.notDetermined,
    };
  }
}

List<Track> _mapTrackMaps(List<Map<String, Object?>> rawTracks) {
  final seen = <String>{};
  final tracks = <Track>[];

  for (final raw in rawTracks) {
    final track = TrackModel.fromMediaStoreMap(raw);
    if (track.id.isNotEmpty &&
        track.contentUri.isNotEmpty &&
        seen.add(track.id)) {
      tracks.add(track);
    }
  }

  return tracks;
}

LibrarySnapshot _buildLibrarySnapshot(
  List<Track> tracks,
  LibrarySortOption sort,
) {
  final sortedTracks = _sortTracks(tracks, sort);
  return LibrarySnapshot(
    tracks: sortedTracks,
    albums: _groupAlbums(sortedTracks),
    artists: _groupArtists(sortedTracks),
    folders: _groupFolders(sortedTracks),
  );
}

List<Album> _groupAlbums(List<Track> tracks) {
  final byAlbum = <String, List<Track>>{};
  for (final track in tracks) {
    final key = _albumGroupingKey(track);
    byAlbum.putIfAbsent(key, () => <Track>[]).add(track);
  }

  final albums = byAlbum.entries
      .map((entry) => _createAlbum(entry.key, entry.value))
      .toList(growable: false);

  return _sortByText(albums, (album) => album.title);
}

String _albumGroupingKey(Track track) {
  return 'id:${track.albumId}|album:${track.album.toLowerCase()}|artist:${track.artist.toLowerCase()}';
}

Album _createAlbum(String key, List<Track> tracks) {
  final keyedTracks =
      tracks
          .map((track) => (track: track, title: track.title.toLowerCase()))
          .toList()
        ..sort((a, b) {
          final numberComparison = a.track.trackNumber.compareTo(
            b.track.trackNumber,
          );
          return numberComparison != 0
              ? numberComparison
              : a.title.compareTo(b.title);
        });
  final albumTracks = keyedTracks
      .map((entry) => entry.track)
      .toList(growable: false);
  final first = albumTracks.first;

  return Album(
    id: key,
    title: first.album,
    artist: first.artist,
    tracks: albumTracks,
    artworkContentUri: first.contentUri,
    artworkUri: first.artworkUri,
  );
}

List<Artist> _groupArtists(List<Track> tracks) {
  final byArtist = <String, List<Track>>{};
  final albumsByArtist = <String, Map<String, List<Track>>>{};

  for (final track in tracks) {
    final artistKey = track.artist.toLowerCase();
    byArtist.putIfAbsent(artistKey, () => <Track>[]).add(track);
    final albumKey = _albumGroupingKey(track);
    albumsByArtist
        .putIfAbsent(artistKey, () => <String, List<Track>>{})
        .putIfAbsent(albumKey, () => <Track>[])
        .add(track);
  }

  final artists = byArtist.entries
      .map((entry) {
        final artistTracks = _sortByText(entry.value, (track) => track.title);
        final first = artistTracks.first;
        final artistAlbums = albumsByArtist[entry.key]!.entries
            .map((albumEntry) => _createAlbum(albumEntry.key, albumEntry.value))
            .toList(growable: false);

        return Artist(
          id: first.artistId != '0' ? first.artistId : entry.key,
          name: first.artist,
          albums: _sortByText(artistAlbums, (album) => album.title),
          tracks: artistTracks,
          artworkContentUri: first.contentUri,
          artworkUri: first.artworkUri,
        );
      })
      .toList(growable: false);

  return _sortByText(artists, (artist) => artist.name);
}

List<AudioFolder> _groupFolders(List<Track> tracks) {
  final byFolder = <String, List<Track>>{};
  for (final track in tracks) {
    final path = track.relativePath.isEmpty ? 'Music' : track.relativePath;
    byFolder.putIfAbsent(path, () => <Track>[]).add(track);
  }

  final folders = byFolder.entries.map((entry) {
    final segments = entry.key
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList();
    final name = segments.isNotEmpty ? segments.last : entry.key;
    final folderTracks = _sortByText(entry.value, (track) => track.title);
    return AudioFolder(
      relativePath: entry.key,
      name: name,
      tracks: folderTracks,
    );
  }).toList();

  return _sortByText(folders, (folder) => folder.name);
}

List<Track> _sortTracks(List<Track> tracks, LibrarySortOption sort) {
  switch (sort) {
    case LibrarySortOption.titleAsc:
      return _sortByText(tracks, (track) => track.title);
    case LibrarySortOption.artistAsc:
      return _sortByText(tracks, (track) => track.artist);
    case LibrarySortOption.albumAsc:
      return _sortByText(tracks, (track) => track.album);
    case LibrarySortOption.recentlyAdded:
      return List<Track>.from(tracks)
        ..sort((a, b) => b.dateModifiedMs.compareTo(a.dateModifiedMs));
    case LibrarySortOption.durationDesc:
      return List<Track>.from(tracks)
        ..sort((a, b) => b.duration.compareTo(a.duration));
  }
}

List<T> _sortByText<T>(List<T> values, String Function(T) keyOf) {
  final keyedValues =
      values
          .map((value) => (value: value, key: keyOf(value).toLowerCase()))
          .toList()
        ..sort((a, b) => a.key.compareTo(b.key));
  return keyedValues.map((entry) => entry.value).toList(growable: false);
}
