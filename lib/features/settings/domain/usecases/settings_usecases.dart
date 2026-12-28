import 'package:shahmelo/features/settings/domain/entities/user_settings.dart';
import 'package:shahmelo/features/settings/domain/repositories/settings_repository.dart';

class LoadSettingsUseCase {
  const LoadSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<UserSettings> call() => _repository.loadSettings();
}

class SaveThemeModeUseCase {
  const SaveThemeModeUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(AppThemeMode mode) => _repository.saveThemeMode(mode);
}

class SaveGaplessPlaybackUseCase {
  const SaveGaplessPlaybackUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(bool enabled) => _repository.saveGaplessPlayback(enabled);
}
