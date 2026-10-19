import 'dart:async';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/features/reachability/reachability.dart';
import 'package:app/features/users/users.dart';
import 'package:core/core.dart';

import '../../domain/repositories/app_bootstrap_repository.dart';

@LazySingleton(as: AppBootstrapRepository)
class AppBootstrapRepositoryImpl implements AppBootstrapRepository {
  final InitializeAuthSessionUseCase _initializeAuthSessionUseCase;
  final ReloadMyUserUseCase _reloadMyUser;
  final WaitForReachabilityUseCase _waitForReachability;
  final _established = Completer<void>();
  var _started = false;

  AppBootstrapRepositoryImpl(this._initializeAuthSessionUseCase, this._reloadMyUser, this._waitForReachability);

  @override
  Future<void> get established => _established.future;

  @override
  void start() {
    if (_started) {
      return;
    }
    _started = true;
    _doStart();
  }

  void _doStart() async {
    // Warm up the API client: starting background isolates
    // await initApiWorkers();

    final reachabilityReady = _waitForReachability();

    // Build establishing gates in the desired order, then initialize auth once.
    final authEstablished = _initializeAuthSessionUseCase([
      AuthSessionGate(
        key: 'user_info',
        label: 'Fetching user info',
        work: () async {
          final state = await _reloadMyUser();
          if (state case ValueStateLoadFailed(:final error, :final value)) {
            // Cold start offline: keep session if we already hydrated a cached profile.
            if (value != null && error.isType(.network)) {
              return;
            }
            throw error;
          }
          if (state case ValueStateEmpty()) {
            throw AppError('User profile is not available');
          }
        },
      ),
    ]);

    await reachabilityReady;
    await authEstablished;

    _established.complete();
  }
}
