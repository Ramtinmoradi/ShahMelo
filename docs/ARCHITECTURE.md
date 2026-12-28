# Architecture

Shahmelo follows Feature-First Clean Architecture with one-way dependencies:

```text
Presentation -> Domain <- Data
                     |
                     v
                abstractions
```

## Project boundaries

- `lib/app/`: application bootstrap, root widget, GoRouter routes, and
  bottom-navigation shell.
- `lib/core/`: shared infrastructure. It must not import feature modules.
  - `design_system/`: monochrome colors, typography, spacing, radius, themes,
    and reusable widgets such as `TrackTile`, `ArtworkWidget`,
    `SelectionCheckbox`, and state views.
  - `database/`: Drift-backed SQLite database and versioned migrations.
  - `platform/`: Android MethodChannel/EventChannel contracts and adapters.
  - `error/`: shared application exceptions and failures.
  - `di/`: centralized GetIt registration in `service_locator.dart` with
    exports collected in `service_locator_imports.dart`.
- `lib/shared/domain/entities/`: immutable entities reused by multiple
  features, including Track, Album, Artist, AudioFolder, Playlist, and
  LibrarySnapshot.
- `lib/features/`: independent home, library, albums, artists, folders,
  player, playlists, favorites, search, settings, and sleep-timer modules.

## Feature dependency flow

Each feature owns its domain repository contract and use cases. Data
implementations depend on those contracts and encapsulate local database,
MediaStore, and audio-service details. Presentation BLoCs and Cubits depend
on use cases rather than DataSources or Drift.

The Player domain owns playback-facing types such as RepeatModeOption.
MediaStore scan progress is translated into a Library domain entity before it
reaches the presentation layer.

## State management

- BLoC: Library, Player, and Playlist.
- Cubit: Favorites, Settings, SleepTimer, and Search.

## Dependency injection

All registrations live in `core/di/service_locator.dart`. The top-level
`init()` method only calls feature-specific registration methods, in
dependency order. Imports and exports required by the service locator are
centralized in `service_locator_imports.dart`.

## Performance

MediaStore queries execute on a native background executor. Dart-side Media
Store map parsing, collection grouping, and sorting run through background
isolates. Artwork requests are deduplicated and held in a bounded in-memory
LRU cache.
