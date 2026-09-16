import 'package:equatable/equatable.dart';

import 'app_theme_mode.dart';

class AppSettings extends Equatable {
  final AppThemeMode themeMode;

  const AppSettings({this.themeMode = AppThemeMode.system});

  AppSettings copyWith({AppThemeMode? themeMode}) {
    return AppSettings(themeMode: themeMode ?? this.themeMode);
  }

  @override
  List<Object> get props => [themeMode];
}
