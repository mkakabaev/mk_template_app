import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/features/settings/settings.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/router.dart';

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    final settings = getIt<ObserveSettingsUseCase>()();
    return StreamBuilder<AppThemeMode>(
      stream: settings.map((value) => value.themeMode).distinct(),
      initialData: settings.value.themeMode,
      builder: (context, snapshot) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
        darkTheme: ThemeData.dark(),
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple)),
        themeMode: switch (snapshot.requireData) {
          AppThemeMode.system => ThemeMode.system,
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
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
