import 'dart:async';

import 'package:auth/auth.dart';
import 'package:backend_client/backend_client.dart';
import 'package:collection/collection.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:local_store/local_store.dart';
import 'package:mk_kit/mk_kit.dart';
import 'package:rxdart/rxdart.dart' show ConnectableStreamExtensions;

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
  var _pending = Future<void>.value();

  @override
  ValueStream<ValueState<User>> get myUser => _myUserHost.valueStream;

  @override
  ValueStream<ValueState<Users>> get users => _usersHost.valueStream;

  UsersRepositoryImpl(this._apiClient, this._localStore, ObserveAuthSessionUseCase observeAuthSessionUseCase)
    : _sessions = observeAuthSessionUseCase() {
    _myUserHost = ValueStateHost(
      fetch: _loadMyUserFromNetwork,
      readCache: _readCachedUser,
      writeCache: _writeMyUserCache,
    );
    _usersHost = ValueStateHost(
      fetch: _loadUsersFromNetwork,
      readCache: _readCachedUsers,
      writeCache: _writeUsersCache,
    );

    // `initial` only drops memory. Disk stays until a real sign-out.
    _disposeBag.subscriptions <<
        _sessions.listen((session) {
          if (session is AuthSessionSignedOut) {
            _resetMemory();
            unawaited(_enqueue(_clearDisk));
            return;
          }
          if (!session.isSignedIn && !session.isEstablishing) {
            _resetMemory();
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
    await _awaitDiskIdle();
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
    await _awaitDiskIdle();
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
    await _awaitDiskIdle();
    return (await _apiClient.getUsers()).map((dto) => dto.toUsers());
  }

  Future<void> _writeUsersCache(Users users) {
    return _localStore.replaceUsers(users.items.map((user) => user.toLocalUserDto()).toList());
  }

  void _resetMemory() {
    _myUserHost.reset();
    _usersHost.reset();
  }

  Future<void> _clearDisk() => _localStore.clearAll();

  /// Waits for any in-flight sign-out disk clear before cache/network I/O.
  Future<void> _awaitDiskIdle() => _enqueue(() async {});

  Future<void> _enqueue(Future<void> Function() action) {
    final result = _pending.then((_) => action()); // ignore: prefer-async-await
    _pending = result.then((_) {}, onError: (Object _, StackTrace _) {}); // ignore: prefer-async-await
    return result;
  }

  FutureResult<User> _loadMyUserFromNetwork() async {
    await _awaitDiskIdle();
    return (await _apiClient.getMyUser()).map((dto) => dto.toUser());
  }

  Future<void> _writeMyUserCache(User user) => _localStore.replaceUser(user.toLocalUserDto());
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
