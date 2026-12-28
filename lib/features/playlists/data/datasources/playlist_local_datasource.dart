import 'package:drift/drift.dart';
import 'package:shahmelo/core/database/app_database.dart';
import 'package:shahmelo/shared/domain/entities/playlist_and_permission.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class PlaylistLocalDataSource {
  const PlaylistLocalDataSource({required AppDatabase database})
    : _database = database;

  final AppDatabase _database;

  Future<List<Playlist>> fetchAllPlaylists() async {
    final playlistRows = await _database.customSelect('''
      SELECT id, name, created_at_ms, updated_at_ms
      FROM playlists
      ORDER BY updated_at_ms DESC
      ''').get();

    final playlists = <Playlist>[];
    for (final row in playlistRows) {
      final id = row.read<int>('id');
      final trackRows = await _database
          .customSelect(
            '''
        SELECT track_id, position, title_snapshot, artist_snapshot,
               duration_ms_snapshot, content_uri_snapshot
        FROM playlist_tracks
        WHERE playlist_id = ?
        ORDER BY position ASC
        ''',
            variables: [Variable.withInt(id)],
          )
          .get();

      final refs = trackRows
          .map(
            (tr) => PlaylistTrackRef(
              trackId: tr.read<String>('track_id'),
              position: tr.read<int>('position'),
              titleSnapshot: tr.read<String>('title_snapshot'),
              artistSnapshot: tr.read<String>('artist_snapshot'),
              durationMsSnapshot: tr.read<int>('duration_ms_snapshot'),
              contentUriSnapshot: tr.read<String>('content_uri_snapshot'),
            ),
          )
          .toList(growable: false);

      playlists.add(
        Playlist(
          id: id,
          name: row.read<String>('name'),
          createdAtMs: row.read<int>('created_at_ms'),
          updatedAtMs: row.read<int>('updated_at_ms'),
          trackRefs: refs,
        ),
      );
    }
    return playlists;
  }

  Future<int> createPlaylist({
    required String name,
    required List<Track> tracks,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return _database.transaction(() async {
      final playlistId = await _database.customInsert(
        '''
        INSERT INTO playlists (name, created_at_ms, updated_at_ms)
        VALUES (?, ?, ?)
        ''',
        variables: [
          Variable.withString(name.trim()),
          Variable.withInt(now),
          Variable.withInt(now),
        ],
      );

      for (var i = 0; i < tracks.length; i++) {
        final track = tracks[i];
        await _database.customInsert(
          '''
          INSERT OR IGNORE INTO playlist_tracks (
            playlist_id, track_id, position, title_snapshot,
            artist_snapshot, duration_ms_snapshot, content_uri_snapshot
          ) VALUES (?, ?, ?, ?, ?, ?, ?)
          ''',
          variables: [
            Variable.withInt(playlistId),
            Variable.withString(track.id),
            Variable.withInt(i),
            Variable.withString(track.title),
            Variable.withString(track.artist),
            Variable.withInt(track.duration.inMilliseconds),
            Variable.withString(track.contentUri),
          ],
        );
      }
      return playlistId;
    });
  }

  Future<void> renamePlaylist({
    required int playlistId,
    required String name,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _database.customUpdate(
      'UPDATE playlists SET name = ?, updated_at_ms = ? WHERE id = ?',
      variables: [
        Variable.withString(name.trim()),
        Variable.withInt(now),
        Variable.withInt(playlistId),
      ],
    );
  }

  Future<void> deletePlaylist(int playlistId) async {
    await _database.customUpdate(
      'DELETE FROM playlists WHERE id = ?',
      variables: [Variable.withInt(playlistId)],
    );
  }

  Future<void> addTracksToPlaylist({
    required int playlistId,
    required List<Track> tracks,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _database.transaction(() async {
      final maxRow = await _database
          .customSelect(
            'SELECT COALESCE(MAX(position), -1) AS max_pos FROM playlist_tracks WHERE playlist_id = ?',
            variables: [Variable.withInt(playlistId)],
          )
          .getSingle();
      var nextPos = maxRow.read<int>('max_pos') + 1;

      for (final track in tracks) {
        await _database.customInsert(
          '''
          INSERT OR IGNORE INTO playlist_tracks (
            playlist_id, track_id, position, title_snapshot,
            artist_snapshot, duration_ms_snapshot, content_uri_snapshot
          ) VALUES (?, ?, ?, ?, ?, ?, ?)
          ''',
          variables: [
            Variable.withInt(playlistId),
            Variable.withString(track.id),
            Variable.withInt(nextPos++),
            Variable.withString(track.title),
            Variable.withString(track.artist),
            Variable.withInt(track.duration.inMilliseconds),
            Variable.withString(track.contentUri),
          ],
        );
      }
      await _database.customUpdate(
        'UPDATE playlists SET updated_at_ms = ? WHERE id = ?',
        variables: [Variable.withInt(now), Variable.withInt(playlistId)],
      );
    });
  }

  Future<void> removeTrackFromPlaylist({
    required int playlistId,
    required String trackId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _database.transaction(() async {
      await _database.customUpdate(
        'DELETE FROM playlist_tracks WHERE playlist_id = ? AND track_id = ?',
        variables: [Variable.withInt(playlistId), Variable.withString(trackId)],
      );
      final remaining = await _database
          .customSelect(
            'SELECT id FROM playlist_tracks WHERE playlist_id = ? ORDER BY position ASC',
            variables: [Variable.withInt(playlistId)],
          )
          .get();
      for (var i = 0; i < remaining.length; i++) {
        await _database.customUpdate(
          'UPDATE playlist_tracks SET position = ? WHERE id = ?',
          variables: [
            Variable.withInt(i),
            Variable.withInt(remaining[i].read<int>('id')),
          ],
        );
      }
      await _database.customUpdate(
        'UPDATE playlists SET updated_at_ms = ? WHERE id = ?',
        variables: [Variable.withInt(now), Variable.withInt(playlistId)],
      );
    });
  }

  Future<void> reorderTracks({
    required int playlistId,
    required List<String> orderedTrackIds,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _database.transaction(() async {
      for (var i = 0; i < orderedTrackIds.length; i++) {
        await _database.customUpdate(
          'UPDATE playlist_tracks SET position = ? WHERE playlist_id = ? AND track_id = ?',
          variables: [
            Variable.withInt(i),
            Variable.withInt(playlistId),
            Variable.withString(orderedTrackIds[i]),
          ],
        );
      }
      await _database.customUpdate(
        'UPDATE playlists SET updated_at_ms = ? WHERE id = ?',
        variables: [Variable.withInt(now), Variable.withInt(playlistId)],
      );
    });
  }
}
