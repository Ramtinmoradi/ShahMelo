import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shahmelo/core/database/app_database.dart';

void main() {
  test('upgrades schema version 1 without losing persisted data', () async {
    final directory = await Directory.systemTemp.createTemp(
      'shahmelo_db_migration',
    );
    final file = File('${directory.path}/legacy.db');
    var database = AppDatabase(NativeDatabase(file));

    try {
      await database.customInsert(
        '''
        INSERT INTO playlists (name, created_at_ms, updated_at_ms)
        VALUES (?, ?, ?)
        ''',
        variables: [
          Variable.withString('Legacy playlist'),
          Variable.withInt(100),
          Variable.withInt(200),
        ],
      );
      await database.customInsert(
        '''
        INSERT INTO favorites (
          track_id, added_at_ms, title_snapshot, artist_snapshot,
          duration_ms_snapshot, content_uri_snapshot
        ) VALUES (?, ?, ?, ?, ?, ?)
        ''',
        variables: [
          Variable.withString('track-1'),
          Variable.withInt(300),
          Variable.withString('Legacy track'),
          Variable.withString('Legacy artist'),
          Variable.withInt(180000),
          Variable.withString('content://media/audio/1'),
        ],
      );

      await database.customStatement(
        'DROP INDEX IF EXISTS idx_playlist_tracks_order;',
      );
      await database.customStatement(
        'DROP INDEX IF EXISTS idx_playlists_updated_at;',
      );
      await database.customStatement(
        'DROP INDEX IF EXISTS idx_favorites_added_at;',
      );
      await database.customStatement(
        'DROP INDEX IF EXISTS idx_recently_played_at;',
      );
      await database.customStatement('PRAGMA user_version = 1;');
      await database.close();

      database = AppDatabase(NativeDatabase(file));

      final playlists = await database
          .customSelect('SELECT name, created_at_ms FROM playlists')
          .get();
      final favorites = await database
          .customSelect('SELECT track_id, title_snapshot FROM favorites')
          .get();

      expect(playlists, hasLength(1));
      expect(playlists.single.read<String>('name'), 'Legacy playlist');
      expect(playlists.single.read<int>('created_at_ms'), 100);
      expect(favorites, hasLength(1));
      expect(favorites.single.read<String>('track_id'), 'track-1');
      expect(favorites.single.read<String>('title_snapshot'), 'Legacy track');

      final indexes = await database
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
          .get();
      final indexNames = indexes.map((row) => row.read<String>('name')).toSet();

      expect(indexNames, contains('idx_playlist_tracks_order'));
      expect(indexNames, contains('idx_playlists_updated_at'));
      expect(indexNames, contains('idx_favorites_added_at'));
      expect(indexNames, contains('idx_recently_played_at'));
      final schemaVersion = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(schemaVersion.read<int>('user_version'), 2);
    } finally {
      await database.close();
      await directory.delete(recursive: true);
    }
  });
}
