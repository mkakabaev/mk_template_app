import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/posts/data/repositories/posts_repository+impl.dart';
import 'package:app/features/posts/domain/entities/post.dart';
import 'package:app/features/posts/domain/entities/post_id.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/api_client/api_client.dart';
import 'package:app/services/local_store/local_store.dart';

import '../../../../support/fakes/api_client_fake.dart';
import '../../../../support/fakes/local_store_fake.dart';

void main() {
  late FakeApiClient api;
  late FakeLocalStore store;
  late BehaviorSubject<ValueState<User>> users;

  setUp(() {
    api = FakeApiClient();
    store = FakeLocalStore();
    users = BehaviorSubject<ValueState<User>>();
  });

  tearDown(() async {
    await users.close();
    await api.close();
    await store.close();
  });

  PostsRepositoryImpl buildRepo() => PostsRepositoryImpl(api, store, _ScriptedObserveMyUserUseCase(users));

  const userId = UserIdDto('3');

  User user() => User(id: UserId.fromWire(userId.value), username: 'ada', firstName: 'Ada', lastName: 'Lovelace');

  Post post() => Post(
    id: PostId.fromWire('7'),
    userId: UserId.fromWire(userId.value),
    title: 'Hello',
    body: 'Body',
    tags: const ['dart'],
    commentsCount: 2,
  );

  LocalPostDto localPost() =>
      LocalPostDto(id: '7', userId: userId.value, title: 'Hello', body: 'Body', tags: const ['dart'], commentsCount: 2);

  PostsDto postsDto() => PostsDto(
    posts: [
      PostDto(
        id: const PostIdDto('7'),
        title: 'Hello',
        body: 'Body',
        userId: userId,
        tags: const ['dart'],
        commentsCount: 2,
      ),
    ],
  );

  test('waits for the user id, then maps posts and the wire id', () async {
    api.postsResult = Result.value(postsDto());
    final pending = buildRepo().reloadMyPosts();
    await pumpEventQueue();
    expect(api.postsRequests, isEmpty);

    users.add(ValueState.loaded(user()));
    final state = await pending;

    expect(api.postsRequests, [userId]);
    expect(state, ValueState<Posts>.loaded(Posts(items: [post()])));
    expect(await store.getPostsForUser(userId.value), [localPost()]);
  });

  test('maps an empty list', () async {
    api.postsResult = Result.value(const PostsDto());
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));

    final state = await repo.reloadMyPosts();

    expect(state.value, const Posts(items: []));
  });

  test('surfaces an API error as a failed load', () async {
    api.postsResult = Result.error(MyError('down'));
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));

    final state = await repo.reloadMyPosts();

    expect(state, ValueState<Posts>.loadFailed(MyError('down'), null));
  });

  test('serves cached posts when the API fails', () async {
    store.seedPosts(userId.value, [localPost()]);
    api.postsResult = Result.error(MyError('offline'));
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));
    await pumpEventQueue();

    final state = await repo.reloadMyPosts();

    expect(state, ValueState<Posts>.loadFailed(MyError('offline'), Posts(items: [post()])));
  });

  test('clears user data on logout', () async {
    store.seedPosts(userId.value, [localPost()]);
    api.postsResult = Result.value(postsDto());
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));
    await repo.reloadMyPosts();

    users.add(ValueState.empty());
    await pumpEventQueue();

    expect(store.clearUserDataCalls, [userId.value]);
    expect(repo.myPosts.value, ValueState<Posts>.empty());
  });

  test('loads posts for a chosen user', () async {
    api.postsResult = Result.value(postsDto());
    final repo = buildRepo();

    final state = await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    expect(api.postsRequests, [userId]);
    expect(state, ValueState<Posts>.loaded(Posts(items: [post()])));
    expect(await store.getPostsForUser(userId.value), [localPost()]);
  });
}

class _ScriptedObserveMyUserUseCase implements ObserveMyUserUseCase {
  _ScriptedObserveMyUserUseCase(this.users);

  final ValueStream<ValueState<User>> users;

  @override
  ValueStream<ValueState<User>> call() => users;
}
