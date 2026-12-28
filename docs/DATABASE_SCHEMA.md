# Database Schema (Drift / SQLite)

Schema version: `1` (`AppDatabase` with `PRAGMA foreign_keys = ON`).

Tables:
- `playlists`: `id` (PK), `name` (non-empty CHECK), `created_at_ms`, `updated_at_ms`
- `playlist_tracks`: `id` (PK), `playlist_id` (FK CASCADE), `track_id`, `position`, metadata snapshots (`UNIQUE(playlist_id, track_id)`)
- `favorites`: `track_id` (PK), `added_at_ms`, metadata snapshots
- `recently_played`: `track_id` (PK), `played_at_ms`
- `app_settings`: `setting_key` (PK), `setting_value`

MediaStore remains the source of truth for device files; snapshots preserve display metadata when a previously saved file is moved or deleted.
