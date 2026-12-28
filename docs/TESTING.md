# Testing & Validation

Included test suites:
- `test/unit/track_model_and_grouping_test.dart`
- `test/bloc/library_and_search_bloc_test.dart`
- `test/widget/shared_widgets_test.dart`
- `test/database/app_database_test.dart`

Run locally with Flutter SDK installed:
```bash
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```
