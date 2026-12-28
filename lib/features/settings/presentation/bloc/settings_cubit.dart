import 'package:bloc/bloc.dart';
import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melora/core/database/app_database.dart';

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
  SettingsCubit({required AppDatabase database})
      : _database = database,
        super(const SettingsState());

  static const String _keyThemeMode = 'theme_mode';
  static const String _keyGapless = 'gapless_playback';

  final AppDatabase _database;

  Future<void> loadSettings() async {
    final rows = await _database.customSelect(
      'SELECT setting_key, setting_value FROM app_settings',
    ).get();
    final map = <String, String>{
      for (final row in rows)
        row.read<String>('setting_key'): row.read<String>('setting_value'),
    };
    final themeMode = switch (map[_keyThemeMode]) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final gapless = map[_keyGapless] != 'false';
    emit(SettingsState(themeMode: themeMode, gaplessPlayback: gapless));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _save(_keyThemeMode, raw);
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> setGaplessPlayback(bool enabled) async {
    await _save(_keyGapless, enabled ? 'true' : 'false');
    emit(state.copyWith(gaplessPlayback: enabled));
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
