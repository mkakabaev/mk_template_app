import 'package:flutter/material.dart';

import 'package:l10n/l10n.dart';
import 'package:settings/di.dart';
import 'package:ui/ui.dart';

import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/app_theme_mode.dart';
import '../../../domain/use_cases/observe_settings.dart';
import '../../../domain/use_cases/set_device_tag.dart';
import '../../../domain/use_cases/set_theme_mode.dart';
import '../../../navigation_ports.dart';
import '../../shared/device_tag_field.dart';

import 'bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends PageState<SettingsPage, SettingsPageBloc, AppSettings> {
  @override
  SettingsPageBloc createBloc() => .new(
    host,
    observeSettings: getIt<ObserveSettingsUseCase>(),
    setThemeMode: getIt<SetThemeModeUseCase>(),
    setDeviceTag: getIt<SetDeviceTagUseCase>(),
  );

  @override
  Widget buildPage(BuildContext context) {
    final blocState = bloc.state;
    final l10n = context.l10n;
    return Scaffold(
      appBar: ComparisonAppBar.bloc(
        title: Text(l10n.settings),
        riverpodPagesEnabled: getIt<RiverpodPagesGate>().enabled,
        onOpenRiverpod: () => getIt<SwitchToSettingsRiverpod>().push(),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(l10n.appearance, style: Theme.of(context).textTheme.titleMedium),
          ),
          RadioGroup(
            groupValue: blocState.themeMode,
            onChanged: (value) {
              if (value != null) {
                bloc.setThemeMode(value);
              }
            },
            child: Column(
              children: [
                RadioListTile(value: AppThemeMode.light, title: Text(l10n.themeLight)),
                RadioListTile(value: AppThemeMode.dark, title: Text(l10n.themeDark)),
                RadioListTile(value: AppThemeMode.system, title: Text(l10n.themeSystem)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: DeviceTagField(
              value: blocState.deviceTag,
              label: l10n.deviceTag,
              helper: l10n.deviceTagHelper,
              onSubmitted: bloc.setDeviceTag,
            ),
          ),
        ],
      ),
    );
  }
}
