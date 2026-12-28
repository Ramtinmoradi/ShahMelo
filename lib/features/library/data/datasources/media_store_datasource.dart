import 'package:drift/drift.dart';
import 'package:melora/core/database/app_database.dart';
import 'package:melora/core/platform/media_store_platform_adapter.dart';

class MediaStoreDataSource {
  const MediaStoreDataSource({
    required MediaStorePlatformAdapter platformAdapter,
    required AppDatabase database,
  }) : _platformAdapter = platformAdapter,
       _database = database;

  final MediaStorePlatformAdapter _platformAdapter;
  final AppDatabase _database;

  Future<String> checkAudioPermission() =>
      _platformAdapter.checkAudioPermission();

  Future<String> requestAudioPermission() =>
      _platformAdapter.requestAudioPermission();

  Future<bool> openAppSettings() => _platformAdapter.openAppSettings();

  Future<List<Map<String, Object?>>> scanLocalAudio() =>
      _platformAdapter.scanLocalAudio();

  Future<Uint8List?> readArtwork(
    String contentUri, {
    String? artworkUri,
  }) => _platformAdapter.readArtwork(contentUri, artworkUri: artworkUri);

  Future<bool> isUriReadable(String contentUri) =>
      _platformAdapter.isUriReadable(contentUri);

  Stream<ScanProgressEvent> watchScanProgress() =>
      _platformAdapter.watchScanProgress();

  Future<void> recordRecentlyPlayed(String trackId) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await _database.customInsert(
      '''
      INSERT INTO recently_played (track_id, played_at_ms)
      VALUES (?, ?)
      ON CONFLICT(track_id) DO UPDATE SET played_at_ms = excluded.played_at_ms
      ''',
      variables: [Variable.withString(trackId), Variable.withInt(nowMs)],
    );
  }

  Future<List<String>> fetchRecentlyPlayedIds({int limit = 12}) async {
    final rows = await _database
        .customSelect(
          '''
      SELECT track_id
      FROM recently_played
      ORDER BY played_at_ms DESC
      LIMIT ?
      ''',
          variables: [Variable.withInt(limit)],
        )
        .get();
    return rows
        .map((row) => row.read<String>('track_id'))
        .toList(growable: false);
  }
}
