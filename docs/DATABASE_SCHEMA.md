# Database Schema (Drift / SQLite)

Current schema version: `2`.

The database uses Drift's SQLite connection and migration lifecycle, with SQL
statements retained for the existing schema. The table definitions are
centralized in `AppDatabase`; there is no second, disconnected set of Drift
table declarations.

## Tables

- `playlists`: playlist name and creation/update timestamps.
- `playlist_tracks`: playlist membership, order, and metadata snapshots.
  Deleting a playlist cascades to its track rows.
- `favorites`: favorite track IDs and metadata snapshots.
- `recently_played`: the last-played timestamp per track.
- `app_settings`: persisted key/value settings.

MediaStore remains the source of truth for local device files. Playlist and
favorite snapshots preserve display metadata when a source file is moved or
deleted.

## Version 2 migration

Version 2 adds indexes for playlist ordering, recent playlist updates,
favorite ordering, and recently-played ordering. The migration is additive and
does not delete or rewrite user data.

The migration test creates a version 1 database containing playlist and
favorite records, reopens it through the current database migration strategy,
and verifies that the records remain available and the version 2 indexes are
created.

Run the migration test with:

```bash
flutter test test/database/app_database_migration_test.dart
```
