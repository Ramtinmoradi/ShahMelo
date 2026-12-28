import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melora/core/database/app_database.dart';
import 'package:melora/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:melora/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:melora/features/settings/domain/entities/user_settings.dart';
import 'package:melora/shared/domain/entities/track.dart';

Track _track() => const Track(
      id: 'track-1',
      contentUri: 'content://media/external/audio/media/1',
      title: 'Midnight City',
      artist: 'M83',
      album: 'Hurry Up, We Are Dreaming',
      albumId: '1',
      artistId: '1',
      duration: Duration(minutes: 4),
      fileSize: 4096,
      mimeType: 'audio/mpeg',
      displayName: 'midnight-city.mp3',
      relativePath: 'Music',
      dateModifiedMs: 1700000000000,
    );

void main() {
  late AppDatabase database;
  late FavoritesRepositoryImpl favoritesRepository;
  late SettingsRepositoryImpl settingsRepository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    favoritesRepository = FavoritesRepositoryImpl(database: database);
    settingsRepository = SettingsRepositoryImpl(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('favorites can be added and removed through the repository', () async {
    expect(await favoritesRepository.getFavoriteIds(), isEmpty);

    final afterAdd = await favoritesRepository.toggleFavorite(_track());
    expect(afterAdd, contains('track-1'));

    final afterRemove = await favoritesRepository.toggleFavorite(_track());
    expect(afterRemove, isEmpty);
  });

  test('settings persist across repository reloads', () async {
    final initial = await settingsRepository.loadSettings();
    expect(initial.themeMode, AppThemeMode.system);
    expect(initial.gaplessPlayback, isTrue);

    await settingsRepository.saveThemeMode(AppThemeMode.dark);
    await settingsRepository.saveGaplessPlayback(false);

    final reloaded = await settingsRepository.loadSettings();
    expect(reloaded.themeMode, AppThemeMode.dark);
    expect(reloaded.gaplessPlayback, isFalse);
  });
}
