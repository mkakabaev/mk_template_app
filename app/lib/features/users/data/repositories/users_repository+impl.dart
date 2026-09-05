import 'dart:async';

import 'package:core/core.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/services/api_client/api_client.dart';

import '../../domain/entities/user.dart';
import '../../domain/entities/user_id.dart';
import '../../domain/repositories/users_repository.dart';

@LazySingleton(as: UsersRepository)
class UsersRepositoryImpl implements UsersRepository {
  final _disposeBag = DisposeBag();
  final AuthorizedApiClient _apiClient;
  late final ValueStateHost<User> _myUserHost;

  UsersRepositoryImpl(this._apiClient, GetAuthSessionUseCase getAuthSessionUseCase) {
    _myUserHost = ValueStateHost(() async {
      try {
        return (await _apiClient.getMyUser()).map(
          (r) => User(
            username: r.username,
            firstName: r.firstName,
            lastName: r.lastName,
            imageUrl: r.imageUrl,
            id: UserId.fromWire(r.id.value),
          ),
        );
      } catch (e) {
        return Result.error(MyError.from(e));
      }
    });

    // Reset user data when the session ends (sign-out or establishing failure).
    // Loading is driven by the establishing gate registered in app bootstrap.
    _disposeBag.subscriptions <<
        getAuthSessionUseCase().map((s) => s.isSignedIn || s.isEstablishing).distinct().listen((hasSession) {
          if (!hasSession) _myUserHost.reset();
        });
  }

  @override
  ValueStream<ValueState<User>> get myUser => _myUserHost.valueStream;

  @override
  FutureResult<void> updateMyUser({required User user}) async {
    _myUserHost.updateLoaded(user);
    return Result.value(null);
  }

  @override
  Future<ValueState<User>> reloadMyUser() => _myUserHost.reload();
}
