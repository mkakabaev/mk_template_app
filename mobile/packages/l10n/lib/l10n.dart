import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';

export 'l10n/generated/app_localizations.dart';

/// Delegates for [MaterialApp.localizationsDelegates].
///
/// Prefer this over [AppLocalizations.localizationsDelegates]: gen-l10n still
/// wires the deprecated `flutter_localizations` Material/Cupertino delegates,
/// which do not satisfy `package:material_ui` widgets on Flutter 3.50+.
// ignore: avoid-dynamic
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
