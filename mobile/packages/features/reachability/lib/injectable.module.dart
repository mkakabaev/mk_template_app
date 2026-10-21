// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:injectable/injectable.dart' as _i526;
import 'package:reachability/src/data/data_sources/reachability_data_source.dart'
    as _i804;
import 'package:reachability/src/data/data_sources/reachability_data_source_impl.dart'
    as _i421;
import 'package:reachability/src/data/repositories/reachability_repository_impl.dart'
    as _i279;
import 'package:reachability/src/domain/repositories/reachability_repository.dart'
    as _i477;
import 'package:reachability/src/domain/use_cases/observe_reachability.dart'
    as _i833;
import 'package:reachability/src/domain/use_cases/wait_for_reachability.dart'
    as _i962;

class ReachabilityPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i804.ReachabilityDataSource>(
        () => _i421.ReachabilityDataSourceImpl());
    gh.lazySingleton<_i477.ReachabilityRepository>(() =>
        _i279.ReachabilityRepositoryImpl(gh<_i804.ReachabilityDataSource>()));
    gh.factory<_i833.ObserveReachabilityUseCase>(() =>
        _i833.ObserveReachabilityUseCase(gh<_i477.ReachabilityRepository>()));
    gh.factory<_i962.WaitForReachabilityUseCase>(() =>
        _i962.WaitForReachabilityUseCase(gh<_i477.ReachabilityRepository>()));
  }
}
