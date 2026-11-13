import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app/app_config.dart';
import 'package:app/di/di.dart';
import 'package:app/navigation/create_router.dart';
import 'package:app/services/image_service/image_service.dart';
import 'package:l10n/l10n.dart';
import 'package:settings/settings.dart';
import 'package:ui/ui.dart';

class App extends StatelessWidget {
  final _router = createAppRouter();
  final _settings = getIt<ObserveSettingsUseCase>()();
  final AppConfig _config = getIt();
  final ImageService _imageService = getIt();

  new({super.key});

  @override
  Widget build(BuildContext context) {
    return ImageCacheScope(
      cacheManager: _imageService.cacheManager,
      child: StreamBuilder<AppThemeMode>(
        stream: _settings.map((value) => value.themeMode).distinct(),
        initialData: _settings.value.themeMode,
        builder: (context, snapshot) => MaterialApp.router(
          title: _config.title,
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
      ),
    );
  }
}
