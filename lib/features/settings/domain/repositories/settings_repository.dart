import 'package:shahmelo/features/settings/domain/entities/user_settings.dart';

abstract interface class SettingsRepository {
  Future<UserSettings> loadSettings();

  Future<void> saveThemeMode(AppThemeMode mode);

  Future<void> saveGaplessPlayback(bool enabled);
}
