import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

/// Pumps [page] under a [MaterialApp] so theme, navigation, and
/// [ScaffoldMessenger] exist. Register fakes in GetIt before calling this if
/// the page looks them up in `createBloc()`.
Future<void> pumpPage(WidgetTester tester, Widget page, {Locale? locale}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: page,
    ),
  );
}
