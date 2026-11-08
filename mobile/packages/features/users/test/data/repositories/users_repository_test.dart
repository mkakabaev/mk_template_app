import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:auth/auth.dart';
import 'package:backend_client/src/api_client/api_client.dart';
import 'package:backend_client/testing.dart';
import 'package:core/core.dart';
import 'package:local_store/local_store.dart';
import 'package:local_store/testing.dart';
import 'package:users/src/data/repositories/users_repository_impl.dart';
import 'package:users/users.dart';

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
    api.getMyUserResult = Result.error(AppError.network('down'));

    final state = await buildRepo().reloadMyUser();

    expect(state, ValueState<User>.loadFailed(AppError.network('down'), null));
  });

  test('serves cached profile when the API is offline', () async {
    store.seedUser(localUser());
    api.getMyUserResult = Result.error(AppError.network('offline'));

    final state = await buildRepo().reloadMyUser();

    expect(state, ValueState<User>.loadFailed(AppError.network('offline'), user()));
  });

  test('hydrates cache when the host reloads on first listen', () async {
    store.seedUser(localUser());
    api.getMyUserResult = Result.error(AppError.network('offline'));
    final repo = buildRepo();

    final sub = repo.myUser.listen((_) {});
    await pumpEventQueue();

    expect(repo.myUser.value, ValueState<User>.loadFailed(AppError.network('offline'), user()));
    expect(api.getMyUserCalls, 1);

    await sub.cancel();
  });

  test('hydrates cache in the same turn the session user id is published', () async {
    await session.close();
    session = BehaviorSubject<AuthSession>.seeded(const AuthSession.initial());
    final repo = buildRepo();
    await pumpEventQueue();

    store.seedUser(localUser());
    api.getMyUserResult = Result.error(AppError.network('Connection refused'));
    session.add(const AuthSession.establishing([], '8'));

    final state = await repo.reloadMyUser();

    expect(state, ValueState<User>.loadFailed(AppError.network('Connection refused'), user()));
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
    expect(await store.getUser('8'), isNull);
    expect(store.clearAllCalls, 1);
  });

  test('in-flight myUser reload does not rewrite disk after sign-out', () async {
    final repo = buildRepo();
    final completer = api.getMyUserCompleter = Completer<Result<UserDto>>();

    final reload = repo.reloadMyUser();
    await pumpEventQueue();
    expect(api.getMyUserCalls, 1);

    session.add(const AuthSession.signedOut());
    await pumpEventQueue();
    expect(store.clearAllCalls, 1);
    expect(await store.getUser('8'), isNull);

    completer.complete(Result.value(userDto()));
    await reload;
    await pumpEventQueue();

    expect(repo.myUser.value, isA<ValueStateEmpty<User>>());
    expect(await store.getUser('8'), isNull);
  });

  test('maps the directory and sorts by username', () async {
    api.getUsersResult = Result.value(
      UsersDto(
        users: [
          const UserDto(id: UserIdDto('2'), username: 'grace', firstName: 'Grace', lastName: 'Hopper'),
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
    api.getUsersResult = Result.error(AppError.network('offline'));

    final state = await buildRepo().reloadUsers();

    expect(state, ValueState<Users>.loadFailed(AppError.network('offline'), Users(items: [user()])));
  });

  test('observes one user from the directory', () async {
    api.getUsersResult = Result.value(
      UsersDto(
        users: [
          userDto(),
          const UserDto(id: UserIdDto('2'), username: 'grace', firstName: 'Grace', lastName: 'Hopper'),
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
    expect(await store.getUsers(), isEmpty);
  });

  test('cold restore keeps posts and profiles when establishing without a prior sign-out', () async {
    await session.close();
    session = BehaviorSubject<AuthSession>.seeded(const AuthSession.initial());
    store.seedUser(localUser());
    store.seedPosts('9', const [
      LocalPostDto(id: '10', userId: '9', title: 't', body: 'b', tags: [], commentsCount: 0, likedByMe: true),
    ]);
    api.getMyUserResult = Result.error(AppError.network('offline'));
    final repo = buildRepo();
    await pumpEventQueue();

    session.add(const AuthSession.establishing([], '8'));
    await repo.reloadMyUser();

    expect(store.clearAllCalls, 0);
    expect(await store.getUser('8'), isNotNull);
    expect((await store.getPostsForUser('9')).single.likedByMe, isTrue);
  });

  test('establish after sign-out sees a cleared disk', () async {
    store.seedUser(localUser());
    store.seedPosts('9', const [
      LocalPostDto(id: '10', userId: '9', title: 't', body: 'b', tags: [], commentsCount: 1, likedByMe: true),
    ]);
    store.seedComments('10', const [
      LocalCommentDto(id: '5', postId: '10', userId: '8', body: 'c', username: 'ada', likedByMe: true),
    ]);
    api.getMyUserResult = Result.error(AppError.network('offline'));
    final repo = buildRepo();

    session.add(const AuthSession.signedOut());
    await pumpEventQueue();
    expect(store.clearAllCalls, 1);
    expect(await store.getUsers(), isEmpty);
    expect(await store.getPostsForUser('9'), isEmpty);
    expect(await store.getCommentsForPost('10'), isEmpty);

    session.add(const AuthSession.establishing([], '8'));
    final state = await repo.reloadMyUser();

    expect(store.clearAllCalls, 1);
    expect(state.value, isNull);
    expect(await store.getUsers(), isEmpty);
  });
}

class _ScriptedObserveAuthSessionUseCase implements ObserveAuthSessionUseCase {
  _ScriptedObserveAuthSessionUseCase(this.session);

  final ValueStream<AuthSession> session;

  @override
  ValueStream<AuthSession> call() => session;
}
