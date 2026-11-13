import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static const _seed = Colors.purple;

  static final light = _theme(.light);
  static final dark = _theme(.dark);

  static ThemeData _theme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    return ThemeData(
      colorScheme: colorScheme,
      // InkSparkle needs shaders/ink_sparkle.frag from unit_test_assets. Concurrent
      // IDE test runs can rebuild that folder mid-tap and throw "Asset not found".
      splashFactory: InkRipple.splashFactory,
      extensions: [AppColors.fromScheme(colorScheme)],
    );
  }
}
