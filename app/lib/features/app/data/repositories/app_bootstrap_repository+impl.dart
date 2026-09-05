import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/api_client/api_client.dart';

import '../../domain/entities/app_bootstrap_state.dart';
import '../../domain/repositories/app_bootstrap_repository.dart';

@LazySingleton(as: AppBootstrapRepository)
class AppBootstrapRepositoryImpl implements AppBootstrapRepository {
  final InitializeAuthSessionUseCase _initializeAuthSessionUseCase;
  final ReloadMyUserUseCase _reloadMyUserUseCase;
  final _bootstrapStateSubject = BehaviorSubject<AppBootstrapState>.seeded(AppBootstrapState.initial());

  AppBootstrapRepositoryImpl(
    this._initializeAuthSessionUseCase,
    this._reloadMyUserUseCase,
  ) {
    _bootstrap();
  }

  @override
  Stream<AppBootstrapState> get bootstrapState => _bootstrapStateSubject.stream;

  void _bootstrap() async {
    // Build establishing gates in the desired order, then initialize auth once.
    final auth = await _initializeAuthSessionUseCase([
      AuthSessionGate(
        key: 'user_info',
        label: 'Fetching user info',
        work: () async {
          final state = await _reloadMyUserUseCase();
          if (state case ValueStateLoadFailed(:final error)) throw error;
        },
      ),
    ]);

    // Warm up the API client: starting background isolates
    await initApiWorkers();

    _bootstrapStateSubject.value = AppBootstrapStateReady(authenticated: auth.isSignedIn);
  }
}
