# Shahmelo

Shahmelo is an offline-first Android music player built with Flutter and Kotlin.
It discovers audio stored on the device through Android MediaStore and plays
local files without requiring an account, streaming service, or network
connection.

## Current capabilities

- Local audio discovery with Android MediaStore.
- Songs, albums, artists, and folder browsing.
- Playback queue with reorder and remove actions.
- Background playback and Android media controls through `audio_service`.
- Local playlists and favorites stored in SQLite through Drift.
- Local search, appearance settings, and sleep timer.
- Light and dark monochrome themes.

## Technology

- Flutter / Dart for the application UI and feature modules.
- Kotlin for Android MediaStore access and audio permission handling.
- Feature-first architecture with BLoC/Cubit, UseCases, Repository
  abstractions, and GetIt.
- Drift / SQLite for local settings, playlists, favorites, and history.
- `just_audio`, `audio_service`, and `audio_session` for playback.

## Requirements

- Flutter SDK 3.47 or newer.
- Dart SDK 3.14.2 or newer.
- Java 21 for the Android build configured in CI.
- Android device or emulator with local audio files for end-to-end playback
  validation.

## Setup

```bash
flutter pub get
flutter run
```

Shahmelo asks only for the Android audio-library permission required to discover
local music. It does not request broad all-files access.

## Quality checks

```bash
dart format --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build apk --debug
```

GitHub Actions runs the same formatting, analysis, test, and debug-build
checks on pushes and pull requests.

## Release signing

A production release requires a private Android upload keystore. Follow
[docs/RELEASE.md](docs/RELEASE.md) and keep the keystore and
`android/key.properties` out of version control.

## Project documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Database schema and migrations](docs/DATABASE_SCHEMA.md)
- [Android MediaStore and permissions](docs/ANDROID_MEDIASTORE.md)
- [Audio playback](docs/AUDIO_PLAYBACK.md)
- [Testing](docs/TESTING.md)
- [Release signing](docs/RELEASE.md)
