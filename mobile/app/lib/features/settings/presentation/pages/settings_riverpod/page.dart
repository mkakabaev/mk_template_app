import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app/di/di.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/ui/ui.dart';

import '../../../domain/entities/app_theme_mode.dart';
import '../../../domain/use_cases/set_device_tag.dart';
import '../../../domain/use_cases/set_theme_mode.dart';
import '../../shared/device_tag_field.dart';

import 'provider.dart';

class SettingsPageRiverpod extends ConsumerWidget {
  const SettingsPageRiverpod({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: ComparisonAppBar.riverpod(title: Text(l10n.settings)),
      body: switch (settings) {
        AsyncData(:final value) => ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(l10n.appearance, style: Theme.of(context).textTheme.titleMedium),
            ),
            RadioGroup(
              groupValue: value.themeMode,
              onChanged: (mode) {
                if (mode != null) {
                  unawaited(getIt<SetThemeModeUseCase>()(mode));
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
                value: value.deviceTag,
                label: l10n.deviceTag,
                helper: l10n.deviceTagHelper,
                onSubmitted: (tag) => unawaited(getIt<SetDeviceTagUseCase>()(tag)),
              ),
            ),
          ],
        ),
        AsyncError(:final error) => Center(child: Text('$error')),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
