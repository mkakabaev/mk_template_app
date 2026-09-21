import 'dart:async';

import 'package:core/core.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/services/api_client/api_client.dart';
import 'package:app/services/local_store/local_store.dart';

import '../../domain/entities/user.dart';
import '../../domain/entities/user_id.dart';
import '../../domain/repositories/users_repository.dart';

@LazySingleton(as: UsersRepository)
class UsersRepositoryImpl implements UsersRepository {
  final _disposeBag = DisposeBag();
  final ApiClient _apiClient;
  final LocalStore _localStore;
  late final ValueStateHost<User> _myUserHost;
  int? _sessionUserId;

  @override
  ValueStream<ValueState<User>> get myUser => _myUserHost.valueStream;

  UsersRepositoryImpl(this._apiClient, this._localStore, ObserveAuthSessionUseCase observeAuthSessionUseCase) {
    _myUserHost = ValueStateHost(_loadMyUser);

    final sessions = observeAuthSessionUseCase();
    _sessionUserId = sessions.value.userId;

    // Track session user id for LocalStore hydrate; reset profile when the session ends.
    // Disk rows are cleared via PostsRepository → LocalStore.clearUserData when userId drops.
    _disposeBag.subscriptions <<
        sessions.listen((session) {
          _sessionUserId = session.userId;
          if (!session.isSignedIn && !session.isEstablishing) {
            _myUserHost.reset();
          }
        });
  }

  @override
  FutureResult<void> updateMyUser({required User user}) async {
    _myUserHost.updateLoaded(user);
    await _localStore.replaceUser(user.toLocalUserDto());
    return Result.value(null);
  }

  @override
  Future<ValueState<User>> reloadMyUser() async {
    await _hydrateFromLocalIfNeeded();
    return _myUserHost.reload();
  }

  Future<void> _hydrateFromLocalIfNeeded() async {
    if (_myUserHost.valueStream.value.hasValue) {
      return;
    }
    final userId = _sessionUserId;
    if (userId == null) {
      return;
    }
    final local = await _localStore.getUser(userId);
    if (local != null) {
      _myUserHost.updateLoaded(local.toUser());
    }
  }

  FutureResult<User> _loadMyUser() async {
    try {
      final result = await _apiClient.getMyUser();
      if (result.isError) {
        return Result.error(result.requiredError);
      }
      final user = result.requiredValue.toUser();
      await _localStore.replaceUser(user.toLocalUserDto());
      return Result.value(user);
    } catch (e) {
      return Result.error(MyError.from(e));
    }
  }
}

extension on UserDto {
  User toUser() => User(
    username: username,
    firstName: firstName,
    lastName: lastName,
    imageUrl: imageUrl,
    id: UserId.fromWire(id.value),
  );
}

extension on LocalUserDto {
  User toUser() => User(
    username: username,
    firstName: firstName,
    lastName: lastName,
    imageUrl: imageUrl,
    id: UserId.fromWire(id),
  );
}

extension on User {
  LocalUserDto toLocalUserDto() => LocalUserDto(
    id: id.toWire,
    username: username,
    firstName: firstName,
    lastName: lastName,
    imageUrl: imageUrl,
  );
}
