# Architecture

Melora uses Feature-First Clean Architecture with strict unidirectional dependency rules.

- `lib/app/`: App root (`MeloraApp`), `bootstrap()`, `GoRouter` (`app_router.dart`, `app_routes.dart`), and `BottomNavigationShell`.
- `lib/core/`: Pure cross-cutting infrastructure with zero imports from `lib/features/`:
  - `design_system/`: `AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`, `MeloraThemeExtension`, `AppTheme`, and shared widgets (`TrackTile`, `ArtworkWidget`, `SelectionCheckbox`, `MeloraLogoMark`, `PrimaryButton`, `SecondaryButton`, `AppIconButton`, state views).
  - `database/`: Drift/SQLite `AppDatabase` and typed table definitions.
  - `platform/`: `MediaStoreChannelContract` and `MediaStorePlatformAdapter`.
  - `error/`: Sealed `AppException` and `Failure` hierarchies.
  - `di/`: Centralized `GetIt` registration (`injection.dart`).
- `lib/shared/domain/entities/`: Shared immutable entities (`Track`, `Album`, `Artist`, `AudioFolder`, `Playlist`, `AudioPermissionStatus`).
- `lib/features/`: `home`, `library`, `albums`, `artists`, `folders`, `player`, `playlists`, `favorites`, `search`, `settings`, `sleep_timer`.

State management uses `flutter_bloc` (`LibraryBloc`, `PlayerBloc`, `PlaylistBloc`) and `Cubit` (`FavoritesCubit`, `SettingsCubit`, `SleepTimerCubit`, `SearchCubit`).
