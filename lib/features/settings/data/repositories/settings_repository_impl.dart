import 'package:drift/drift.dart';
import 'package:shahmelo/core/database/app_database.dart';
import 'package:shahmelo/features/settings/domain/entities/user_settings.dart';
import 'package:shahmelo/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl({required AppDatabase database})
    : _database = database;

  static const String _keyThemeMode = 'theme_mode';
  static const String _keyGapless = 'gapless_playback';

  final AppDatabase _database;

  @override
  Future<UserSettings> loadSettings() async {
    final rows = await _database
        .customSelect('SELECT setting_key, setting_value FROM app_settings')
        .get();
    final values = <String, String>{
      for (final row in rows)
        row.read<String>('setting_key'): row.read<String>('setting_value'),
    };

    final themeMode = switch (values[_keyThemeMode]) {
      'light' => AppThemeMode.light,
      'dark' => AppThemeMode.dark,
      _ => AppThemeMode.system,
    };

    return UserSettings(
      themeMode: themeMode,
      gaplessPlayback: values[_keyGapless] != 'false',
    );
  }

  @override
  Future<void> saveThemeMode(AppThemeMode mode) {
    final value = switch (mode) {
      AppThemeMode.light => 'light',
      AppThemeMode.dark => 'dark',
      AppThemeMode.system => 'system',
    };
    return _save(_keyThemeMode, value);
  }

  @override
  Future<void> saveGaplessPlayback(bool enabled) {
    return _save(_keyGapless, enabled ? 'true' : 'false');
  }

  Future<void> _save(String key, String value) async {
    await _database.customInsert(
      '''
      INSERT INTO app_settings (setting_key, setting_value)
      VALUES (?, ?)
      ON CONFLICT(setting_key) DO UPDATE SET setting_value = excluded.setting_value
      ''',
      variables: [Variable.withString(key), Variable.withString(value)],
    );
  }
}
