import 'package:equatable/equatable.dart';

import 'app_theme_mode.dart';

class AppSettings extends Equatable {
  final AppThemeMode themeMode;
  final String deviceTag;

  const AppSettings({this.themeMode = .system, this.deviceTag = ''});

  AppSettings copyWith({AppThemeMode? themeMode, String? deviceTag}) {
    return AppSettings(themeMode: themeMode ?? this.themeMode, deviceTag: deviceTag ?? this.deviceTag);
  }

  @override
  List<Object> get props => [themeMode, deviceTag];
}
