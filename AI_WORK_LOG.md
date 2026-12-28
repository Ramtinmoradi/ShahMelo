# AI Work Log

## 2026-12-28 — Reliability and architecture maintenance

### Scope

Applied the Coach project engineering rules to Shahmelo without changing the
approved Now Playing or Mini Player layout.

### Completed changes

- Hardened artwork loading: invalid images fall back to placeholders, malformed
  embedded artwork is rejected, and the in-memory artwork cache is bounded and
  deduplicates concurrent requests.
- Removed unverified MediaStore artwork URIs from AudioService metadata to
  prevent Android media notification image decoding from crashing.
- Migrated the deprecated Material imports to the standalone
  `material_ui` package and updated deprecated Switch properties.
- Migrated just_audio playlist operations to the current AudioPlayer source APIs.
- Replaced deprecated ReorderableListView callbacks and aligned queue/playlist
  index handling with the adjusted callback index.
- Introduced Playlist, Favorites, and Settings repository contracts and
  use-cases so presentation no longer accesses DataSources or Drift directly.
- Moved RepeatModeOption and MediaStore scan progress types out of Data/Core
  dependencies and into the appropriate domain modules.
- Centralized GetIt registrations in feature-specific methods under
  `core/di/service_locator.dart` and
  `core/di/service_locator_imports.dart`.
- Moved Dart-side MediaStore record parsing, library grouping, and sorting to
  background isolates.
- Added a version 1 to version 2 database migration for query indexes and a
  migration preservation test.
- Removed the obsolete SQLite library package and declared the minimum Flutter
  version required by the standalone Material package.
- Removed the unnecessary POST_NOTIFICATIONS request from the audio-library
  permission flow.
- Replaced debug-key release signing with a private key.properties-based
  release configuration and added a safe template.
- Added GitHub Actions checks for formatting, analysis, tests, and a debug APK.
- Updated the README and architecture, database, testing, and release docs.

### Validation

- Source changes are committed on
  `fix/artwork-decoding-and-audio-metadata`.
- GitHub Actions has started the Flutter CI workflow. Final workflow results
  must be checked before treating analysis, tests, or the APK build as passing.
- Real-device validation remains required for MediaStore behavior, artwork
  decoding, background playback, notification metadata, and frame-jank
  profiling.

### Known limitation

AudioService notification artwork is temporarily omitted until a validated,
locally readable artwork file URI can be provided. Track metadata and transport
controls remain available.
