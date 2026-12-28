import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melora/features/settings/domain/entities/user_settings.dart';
import 'package:melora/features/settings/domain/usecases/settings_usecases.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.gaplessPlayback = true,
  });

  final ThemeMode themeMode;
  final bool gaplessPlayback;

  String get themeModeLabel => switch (themeMode) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System',
      };

  SettingsState copyWith({ThemeMode? themeMode, bool? gaplessPlayback}) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      gaplessPlayback: gaplessPlayback ?? this.gaplessPlayback,
    );
  }

  @override
  List<Object?> get props => [themeMode, gaplessPlayback];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required LoadSettingsUseCase loadSettings,
    required SaveThemeModeUseCase saveThemeMode,
    required SaveGaplessPlaybackUseCase saveGaplessPlayback,
  })  : _loadSettings = loadSettings,
        _saveThemeMode = saveThemeMode,
        _saveGaplessPlayback = saveGaplessPlayback,
        super(const SettingsState());

  final LoadSettingsUseCase _loadSettings;
  final SaveThemeModeUseCase _saveThemeMode;
  final SaveGaplessPlaybackUseCase _saveGaplessPlayback;

  Future<void> loadSettings() async {
    final settings = await _loadSettings();
    emit(
      SettingsState(
        themeMode: _toThemeMode(settings.themeMode),
        gaplessPlayback: settings.gaplessPlayback,
      ),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _saveThemeMode(_toAppThemeMode(mode));
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> setGaplessPlayback(bool enabled) async {
    await _saveGaplessPlayback(enabled);
    emit(state.copyWith(gaplessPlayback: enabled));
  }

  ThemeMode _toThemeMode(AppThemeMode mode) => switch (mode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };

  AppThemeMode _toAppThemeMode(ThemeMode mode) => switch (mode) {
        ThemeMode.light => AppThemeMode.light,
        ThemeMode.dark => AppThemeMode.dark,
        ThemeMode.system => AppThemeMode.system,
      };
}
