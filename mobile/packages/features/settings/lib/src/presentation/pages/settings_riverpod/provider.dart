import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:settings/di.dart';

import '../../../domain/entities/app_settings.dart';
import '../../../domain/use_cases/observe_settings.dart';

part 'provider.g.dart';

@riverpod
Stream<AppSettings> appSettings(Ref _) {
  return getIt<ObserveSettingsUseCase>()();
}
