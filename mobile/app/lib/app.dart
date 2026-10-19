import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:app/app_config.dart';
import 'package:app/di/di.dart';
import 'package:app/features/settings/settings.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/create_router.dart';
import 'package:app/ui/ui.dart';

class App extends StatelessWidget {
  App({super.key});

  final _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    final settings = getIt<ObserveSettingsUseCase>()();
    final config = getIt<AppConfig>();

    return StreamBuilder<AppThemeMode>(
      stream: settings.map((value) => value.themeMode).distinct(),
      initialData: settings.value.themeMode,
      builder: (context, snapshot) => MaterialApp.router(
        title: config.title,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
        darkTheme: AppTheme.dark,
        theme: AppTheme.light,
        themeMode: switch (snapshot.requireData) {
          .system => .system,
          .light => .light,
          .dark => .dark,
        },
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: PointerDeviceKind.values.toSet(),
          // Disable double+ scroll speed. Since Flutter 3.19.0
          multitouchDragStrategy: .latestPointer,
        ),
      ),
    );
  }
}
