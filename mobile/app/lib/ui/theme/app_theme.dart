import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static const _seed = Colors.purple;

  static final light = _theme(.light);
  static final dark = _theme(.dark);

  static ThemeData _theme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    return ThemeData(colorScheme: colorScheme, extensions: [AppColors.fromScheme(colorScheme)]);
  }
}
