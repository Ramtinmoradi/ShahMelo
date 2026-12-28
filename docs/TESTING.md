# Testing and Validation

## Automated suites

- `test/unit/track_model_and_grouping_test.dart`: metadata normalization,
  permission-status mapping, duration formatting, and playlist input rules.
- `test/bloc/library_and_search_bloc_test.dart`: permission, scan outcomes,
  and local-search behavior.
- `test/widget/shared_widgets_test.dart`: TrackTile, selection control,
  empty-state actions, and invalid Artwork fallback.
- `test/database/app_database_test.dart`: playlist persistence and ordering.
- `test/database/app_database_migration_test.dart`: preserves version 1
  playlist/favorite data while upgrading to schema version 2.

## Local checks

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --reporter expanded
flutter build apk --debug
```

GitHub Actions runs these checks for pushes and pull requests.

## Device validation still required

Automated tests cannot fully validate Android MediaStore behavior, audio-focus
interruptions, lock-screen/media notifications, or device-specific image
decoders. Verify those flows on a physical Android device with:

- valid embedded artwork, missing artwork, malformed artwork, and HEIC artwork;
- large local music libraries and repeated fast scrolling;
- background playback, headset disconnect, audio focus interruption, and
  queue manipulation;
- permission denial, permanent denial, and returning from Android Settings.

Record a profile trace when investigating frame skips. A successful analyzer
or unit-test run is not a substitute for measuring jank on the target device.
