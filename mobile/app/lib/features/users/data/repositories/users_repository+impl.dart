import 'dart:async';

import 'package:collection/collection.dart';
import 'package:mk_kit/mk_kit.dart';
import 'package:rxdart/rxdart.dart' show ConnectableStreamExtensions;

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/local_store/local_store.dart';
import 'package:core/core.dart';

import '../../domain/entities/user.dart';
import '../../domain/entities/user_id.dart';
import '../../domain/entities/users.dart';
import '../../domain/repositories/users_repository.dart';

@LazySingleton(as: UsersRepository)
class UsersRepositoryImpl implements UsersRepository {
  final _disposeBag = DisposeBag();
  final ApiClient _apiClient;
  final LocalStore _localStore;
  final ValueStream<AuthSession> _sessions;
  late final ValueStateHost<User> _myUserHost;
  late final ValueStateHost<Users> _usersHost;

  @override
  ValueStream<ValueState<User>> get myUser => _myUserHost.valueStream;

  @override
  ValueStream<ValueState<Users>> get users => _usersHost.valueStream;

  UsersRepositoryImpl(this._apiClient, this._localStore, ObserveAuthSessionUseCase observeAuthSessionUseCase)
    : _sessions = observeAuthSessionUseCase() {
    _myUserHost = ValueStateHost(loader: _loadMyUserFromNetwork, hydrate: _readCachedUser);
    _usersHost = ValueStateHost(loader: _loadUsersFromNetwork, hydrate: _readCachedUsers);

    // Reset profile and directory when the session ends.
    // Disk rows are cleared via PostsRepository → LocalStore.clearUserData when userId drops.
    _disposeBag.subscriptions <<
        _sessions.listen((session) {
          if (!session.isSignedIn && !session.isEstablishing) {
            _myUserHost.reset();
            _usersHost.reset();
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
  Future<ValueState<User>> reloadMyUser() => _myUserHost.reload();

  @override
  Future<ValueState<Users>> reloadUsers() => _usersHost.reload();

  @override
  ValueStream<ValueState<User>> user(UserId userId) {
    final users = _usersHost.valueStream;
    ValueState<User> select(ValueState<Users> state) {
      final user = state.value?.items.where((item) => item.id == userId).firstOrNull;
      return switch (state) {
        ValueStateEmpty() => const ValueState.empty(),
        ValueStateLoading() => ValueState.loading(user),
        ValueStateLoaded() when user != null => ValueState.loaded(user),
        ValueStateLoaded() => const ValueState.empty(),
        ValueStateLoadFailed(:final error) => ValueState.loadFailed(error, user),
      };
    }

    return users.map(select).distinct().shareValueSeeded(select(users.value));
  }

  Future<User?> _readCachedUser() async {
    // Session listen callbacks run in a later microtask. Cold start hydrates in the
    // same turn that publishes the establishing session, so read the current value.
    final userId = _sessions.value.userId;
    if (userId == null) {
      return null;
    }
    final local = await _localStore.getUser(userId);
    return local?.toUser();
  }

  Future<Users?> _readCachedUsers() async {
    final session = _sessions.value;
    if (!session.isSignedIn && !session.isEstablishing) {
      return null;
    }
    final local = await _localStore.getUsers();
    if (local.isEmpty) {
      return null;
    }
    return Users(items: local.map((user) => user.toUser()).sortedForDirectory());
  }

  FutureResult<Users> _loadUsersFromNetwork() async {
    final session = _sessions.value;
    if (!session.isSignedIn && !session.isEstablishing) {
      return Result.error(AppError.unauthorized('Not authenticated'));
    }
    try {
      final result = await _apiClient.getUsers();
      if (result.isError) {
        return Result.error(result.requiredError);
      }
      final users = result.requiredValue.toUsers();
      await _localStore.replaceUsers(users.items.map((user) => user.toLocalUserDto()).toList());
      return Result.value(users);
    } catch (e) {
      return Result.error(AppError.from(e));
    }
  }

  FutureResult<User> _loadMyUserFromNetwork() async {
    try {
      final result = await _apiClient.getMyUser();
      if (result.isError) {
        return Result.error(result.requiredError);
      }
      final user = result.requiredValue.toUser();
      await _localStore.replaceUser(user.toLocalUserDto());
      return Result.value(user);
    } catch (e) {
      return Result.error(AppError.from(e));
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

extension on UsersDto {
  Users toUsers() => Users(items: users.map((user) => user.toUser()).sortedForDirectory());
}

extension on Iterable<User> {
  List<User> sortedForDirectory() => sorted((a, b) {
    final byUsername = a.username.compareTo(b.username);
    if (byUsername != 0) {
      return byUsername;
    }
    return a.id.compareTo(b.id);
  });
}

extension on LocalUserDto {
  User toUser() =>
      User(username: username, firstName: firstName, lastName: lastName, imageUrl: imageUrl, id: UserId.fromWire(id));
}

extension on User {
  LocalUserDto toLocalUserDto() =>
      LocalUserDto(id: id.toWire, username: username, firstName: firstName, lastName: lastName, imageUrl: imageUrl);
}
