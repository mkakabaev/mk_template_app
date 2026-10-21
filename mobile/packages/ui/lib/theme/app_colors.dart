import 'package:flutter/material.dart';

/// Colors that are not Material [ColorScheme] roles.
class AppColors extends ThemeExtension<AppColors> {
  static const _disabledAlpha = 0.38;

  static const _lightSuccess = Color(0xFF1B7F4E);
  static const _lightWarning = Color(0xFFB86E00);
  static const _lightInfo = Color(0xFF1565C0);

  static const _darkSuccess = Color(0xFF8FD9A8);
  static const _darkWarning = Color(0xFFFFCC80);
  static const _darkInfo = Color(0xFF90CAF9);

  final Color success;
  final Color warning;
  final Color info;
  final Color disabled;

  const AppColors({required this.success, required this.warning, required this.info, required this.disabled});

  factory AppColors.fromScheme(ColorScheme scheme) {
    final disabled = scheme.onSurface.withValues(alpha: _disabledAlpha);
    return switch (scheme.brightness) {
      .light => AppColors(success: _lightSuccess, warning: _lightWarning, info: _lightInfo, disabled: disabled),
      .dark => AppColors(success: _darkSuccess, warning: _darkWarning, info: _darkInfo, disabled: disabled),
    };
  }

  @override
  AppColors copyWith({Color? success, Color? warning, Color? info, Color? disabled}) {
    return AppColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      success: _lerp(success, other.success, t),
      warning: _lerp(warning, other.warning, t),
      info: _lerp(info, other.info, t),
      disabled: _lerp(disabled, other.disabled, t),
    );
  }

  static Color _lerp(Color? x, Color? y, double t) {
    final result = Color.lerp(x, y, t);
    if (result == null) {
      assert(false, 'Failed to lerp color $x and $y with t $t');
      return Colors.red;
    }
    return result;
  }

  // ignore: avoid-non-null-assertion
  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>()!;
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!; // ignore: avoid-non-null-assertion
}
