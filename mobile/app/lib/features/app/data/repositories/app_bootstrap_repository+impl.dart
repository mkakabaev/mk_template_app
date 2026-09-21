import 'dart:async';

import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/features/users/users.dart';

import '../../domain/repositories/app_bootstrap_repository.dart';

@LazySingleton(as: AppBootstrapRepository)
class AppBootstrapRepositoryImpl implements AppBootstrapRepository {
  final InitializeAuthSessionUseCase _initializeAuthSessionUseCase;
  final ReloadMyUserUseCase _reloadMyUser;
  final _established = Completer<void>();
  var _started = false;

  AppBootstrapRepositoryImpl(this._initializeAuthSessionUseCase, this._reloadMyUser);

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

    // Build establishing gates in the desired order, then initialize auth once.
    await _initializeAuthSessionUseCase([
      AuthSessionGate(
        key: 'user_info',
        label: 'Fetching user info',
        work: () async {
          final state = await _reloadMyUser();
          if (state case ValueStateLoadFailed(:final error, :final value)) {
            // Cold start offline: keep session if we already hydrated a cached profile.
            if (value != null && (error.type == MyErrorType.offline || error.type == MyErrorType.network)) {
              return;
            }
            throw error;
          }
          if (state case ValueStateEmpty()) {
            throw MyError('User profile is not available');
          }
        },
      ),
    ]);

    _established.complete();
  }
}
