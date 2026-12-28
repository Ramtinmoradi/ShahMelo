import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

class AppDatabase extends GeneratedDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static const int currentSchemaVersion = 2;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS playlists (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL CHECK(length(trim(name)) > 0),
              created_at_ms INTEGER NOT NULL,
              updated_at_ms INTEGER NOT NULL
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS playlist_tracks (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              playlist_id INTEGER NOT NULL REFERENCES playlists(id) ON DELETE CASCADE,
              track_id TEXT NOT NULL,
              position INTEGER NOT NULL,
              title_snapshot TEXT NOT NULL,
              artist_snapshot TEXT NOT NULL,
              duration_ms_snapshot INTEGER NOT NULL,
              content_uri_snapshot TEXT NOT NULL,
              UNIQUE(playlist_id, track_id)
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS favorites (
              track_id TEXT PRIMARY KEY,
              added_at_ms INTEGER NOT NULL,
              title_snapshot TEXT NOT NULL,
              artist_snapshot TEXT NOT NULL,
              duration_ms_snapshot INTEGER NOT NULL,
              content_uri_snapshot TEXT NOT NULL
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS recently_played (
              track_id TEXT PRIMARY KEY,
              played_at_ms INTEGER NOT NULL
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS app_settings (
              setting_key TEXT PRIMARY KEY,
              setting_value TEXT NOT NULL
            );
          ''');
          await _createIndexes();
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 2 && to >= 2) {
            await _createIndexes();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createIndexes() async {
    await customStatement('''
      CREATE INDEX IF NOT EXISTS idx_playlist_tracks_order
      ON playlist_tracks(playlist_id, position);
    ''');
    await customStatement('''
      CREATE INDEX IF NOT EXISTS idx_playlists_updated_at
      ON playlists(updated_at_ms DESC);
    ''');
    await customStatement('''
      CREATE INDEX IF NOT EXISTS idx_favorites_added_at
      ON favorites(added_at_ms DESC);
    ''');
    await customStatement('''
      CREATE INDEX IF NOT EXISTS idx_recently_played_at
      ON recently_played(played_at_ms DESC);
    ''');
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'melora_local_db');
  }
}
