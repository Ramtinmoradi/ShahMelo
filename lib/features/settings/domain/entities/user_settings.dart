import 'package:equatable/equatable.dart';

enum AppThemeMode {
  system,
  light,
  dark,
}

class UserSettings extends Equatable {
  const UserSettings({
    this.themeMode = AppThemeMode.system,
    this.gaplessPlayback = true,
  });

  final AppThemeMode themeMode;
  final bool gaplessPlayback;

  @override
  List<Object?> get props => [themeMode, gaplessPlayback];
}
