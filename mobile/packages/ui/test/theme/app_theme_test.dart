import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ui/ui.dart';

void main() {
  test('light and dark share the seed and carry app colors', () {
    expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(AppTheme.light.extension<AppColors>()?.success, const Color(0xFF1B7F4E));
    expect(AppTheme.dark.extension<AppColors>()?.success, const Color(0xFF8FD9A8));
    expect(AppTheme.light.extension<AppColors>()?.launchBackground, const Color(0xFFFFFFFF));
    expect(AppTheme.dark.extension<AppColors>()?.launchBackground, const Color(0xFF000000));
    expect(
      AppTheme.light.extension<AppColors>()?.disabled,
      AppTheme.light.colorScheme.onSurface.withValues(alpha: 0.38),
    );
    expect(AppTheme.dark.extension<AppColors>()?.disabled, AppTheme.dark.colorScheme.onSurface.withValues(alpha: 0.38));
  });

  testWidgets('context.colors follows the active theme', (tester) async {
    late AppColors colors;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) {
            colors = context.colors;
            return const SizedBox();
          },
        ),
      ),
    );

    final dark = AppColors.fromScheme(AppTheme.dark.colorScheme);
    expect(colors.success, dark.success);
    expect(colors.warning, dark.warning);
    expect(colors.info, dark.info);
    expect(colors.disabled, dark.disabled);
    expect(colors.launchBackground, dark.launchBackground);
  });
}
