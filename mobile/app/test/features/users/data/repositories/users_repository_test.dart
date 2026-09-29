import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/auth/domain/entities/auth_session.dart';
import 'package:app/features/auth/domain/use_cases/observe_auth_session.dart';
import 'package:app/features/users/data/repositories/users_repository+impl.dart';
import 'package:app/features/users/domain/entities/user.dart';
import 'package:app/features/users/domain/entities/user_id.dart';
import 'package:app/features/users/domain/entities/users.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/local_store/local_store.dart';

import '../../../../support/fakes/api_client_fake.dart';
import '../../../../support/fakes/local_store_fake.dart';

void main() {
  late FakeApiClient api;
  late FakeLocalStore store;
  late BehaviorSubject<AuthSession> session;

  setUp(() {
    api = FakeApiClient();
    store = FakeLocalStore();
    session = BehaviorSubject<AuthSession>.seeded(const AuthSession.signedIn('8'));
  });

  tearDown(() async {
    await session.close();
    await api.dispose();
    await store.close();
  });

  UsersRepositoryImpl buildRepo() => UsersRepositoryImpl(api, store, _ScriptedObserveAuthSessionUseCase(session));

  User user({String? imageUrl = 'https://cdn/ada.png'}) {
    return User(id: UserId.fromWire('8'), username: 'ada', firstName: 'Ada', lastName: 'Lovelace', imageUrl: imageUrl);
  }

  UserDto userDto({String? imageUrl = 'https://cdn/ada.png'}) {
    return UserDto(
      id: const UserIdDto('8'),
      username: 'ada',
      firstName: 'Ada',
      lastName: 'Lovelace',
      imageUrl: imageUrl,
    );
  }

  LocalUserDto localUser({String? imageUrl = 'https://cdn/ada.png'}) {
    return LocalUserDto(id: '8', username: 'ada', firstName: 'Ada', lastName: 'Lovelace', imageUrl: imageUrl);
  }

  test('maps the profile, including a missing image', () async {
    final repo = buildRepo();
    api.getMyUserResult = Result.value(userDto());

    final loaded = await repo.reloadMyUser();

    expect(loaded, ValueState<User>.loaded(user()));
    expect(api.getMyUserCalls, 1);
    expect(await store.getUser('8'), localUser());

    api.getMyUserResult = Result.value(userDto(imageUrl: null));
    final withoutImage = await repo.reloadMyUser();

    expect(withoutImage.value?.imageUrl, isNull);
    expect(withoutImage.value?.id, UserId.fromWire('8'));
  });

  test('surfaces an API error as a failed load', () async {
    api.getMyUserResult = Result.error(MyError.network('down'));

    final state = await buildRepo().reloadMyUser();

    expect(state, ValueState<User>.loadFailed(MyError.network('down'), null));
  });

  test('serves cached profile when the API is offline', () async {
    store.seedUser(localUser());
    api.getMyUserResult = Result.error(MyError.offline('offline'));

    final state = await buildRepo().reloadMyUser();

    expect(state, ValueState<User>.loadFailed(MyError.offline('offline'), user()));
  });

  test('hydrates cache when the host reloads on first listen', () async {
    store.seedUser(localUser());
    api.getMyUserResult = Result.error(MyError.offline('offline'));
    final repo = buildRepo();

    final sub = repo.myUser.listen((_) {});
    await pumpEventQueue();

    expect(repo.myUser.value, ValueState<User>.loadFailed(MyError.offline('offline'), user()));
    expect(api.getMyUserCalls, 1);

    await sub.cancel();
  });

  test('hydrates cache in the same turn the session user id is published', () async {
    await session.close();
    session = BehaviorSubject<AuthSession>.seeded(const AuthSession.initial());
    final repo = buildRepo();
    await pumpEventQueue();

    store.seedUser(localUser());
    api.getMyUserResult = Result.error(MyError.offline('Connection refused'));
    session.add(const AuthSession.establishing([], '8'));

    final state = await repo.reloadMyUser();

    expect(state, ValueState<User>.loadFailed(MyError.offline('Connection refused'), user()));
  });

  test('updateMyUser writes the entity and local store without calling the API', () async {
    final repo = buildRepo();
    final edited = user(imageUrl: null);

    final result = await repo.updateMyUser(user: edited);

    expect(result.isValue, isTrue);
    expect(repo.myUser.value, ValueState<User>.loaded(edited));
    expect(api.getMyUserCalls, 0);
    expect(await store.getUser('8'), localUser(imageUrl: null));
  });

  test('clears the profile when the session ends', () async {
    final repo = buildRepo();
    api.getMyUserResult = Result.value(userDto());
    await repo.reloadMyUser();

    session.add(const AuthSession.signedOut());
    await pumpEventQueue();

    expect(repo.myUser.value, isA<ValueStateEmpty<User>>());
  });

  test('maps the directory and sorts by username', () async {
    api.getUsersResult = Result.value(
      UsersDto(
        users: [
          UserDto(id: const UserIdDto('2'), username: 'grace', firstName: 'Grace', lastName: 'Hopper'),
          userDto(),
        ],
      ),
    );

    final loaded = await buildRepo().reloadUsers();

    expect(loaded.value?.items.map((user) => user.username).toList(), ['ada', 'grace']);
    expect(api.getUsersCalls, 1);
    expect((await store.getUsers()).map((user) => user.id).toSet(), {'8', '2'});
  });

  test('serves the cached directory when the API is offline', () async {
    store.seedUser(localUser());
    api.getUsersResult = Result.error(MyError.offline('offline'));

    final state = await buildRepo().reloadUsers();

    expect(state, ValueState<Users>.loadFailed(MyError.offline('offline'), Users(items: [user()])));
  });

  test('observes one user from the directory', () async {
    api.getUsersResult = Result.value(
      UsersDto(
        users: [
          userDto(),
          UserDto(id: const UserIdDto('2'), username: 'grace', firstName: 'Grace', lastName: 'Hopper'),
        ],
      ),
    );
    final repo = buildRepo();
    await repo.reloadUsers();

    expect(repo.user(UserId.fromWire('8')).value, ValueState<User>.loaded(user()));
    expect(repo.user(UserId.fromWire('3')).value, const ValueState<User>.empty());

    final observed = repo.user(UserId.fromWire('8'));
    final sub = observed.listen((_) {});
    api.getUsersResult = Result.value(UsersDto(users: [userDto(imageUrl: null)]));
    await repo.reloadUsers();
    await pumpEventQueue();

    expect(observed.value.value?.imageUrl, isNull);
    await sub.cancel();
  });

  test('clears the directory when the session ends', () async {
    final repo = buildRepo();
    api.getUsersResult = Result.value(UsersDto(users: [userDto()]));
    await repo.reloadUsers();

    session.add(const AuthSession.signedOut());
    await pumpEventQueue();

    expect(repo.users.value, isA<ValueStateEmpty<Users>>());
  });
}

class _ScriptedObserveAuthSessionUseCase implements ObserveAuthSessionUseCase {
  _ScriptedObserveAuthSessionUseCase(this.session);

  final ValueStream<AuthSession> session;

  @override
  ValueStream<AuthSession> call() => session;
}
