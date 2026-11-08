import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:backend_client/src/api_client/api_client.dart';
import 'package:backend_client/src/realtime/dtos/like_updated_message_dto.dart';
import 'package:backend_client/testing.dart';
import 'package:core/core.dart';
import 'package:local_store/local_store.dart';
import 'package:local_store/testing.dart';
import 'package:posts/posts.dart';
import 'package:posts/src/data/repositories/posts_repository_impl.dart';
import 'package:users/users.dart';

void main() {
  late FakeApiClient api;
  late FakeLocalStore store;
  late FakeRealtimeClient realtime;
  late BehaviorSubject<ValueState<User>> users;

  setUp(() {
    api = FakeApiClient();
    store = FakeLocalStore();
    realtime = FakeRealtimeClient();
    users = BehaviorSubject<ValueState<User>>();
  });

  tearDown(() async {
    await realtime.dispose();
    await users.close();
    await store.close();
  });

  PostsRepositoryImpl buildRepo() => PostsRepositoryImpl(api, store, realtime, _ScriptedObserveMyUserUseCase(users));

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

  PostsDto postsDto() => const PostsDto(
    posts: [
      PostDto(id: PostIdDto('7'), title: 'Hello', body: 'Body', userId: userId, tags: ['dart'], commentsCount: 2),
    ],
  );

  test('maps an empty list', () async {
    api.postsResult = Result.value(const PostsDto());
    final repo = buildRepo();

    final state = await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    expect(state.value, const Posts(items: []));
  });

  test('surfaces an API error as a failed load', () async {
    api.postsResult = Result.error(AppError('down'));
    final repo = buildRepo();

    final state = await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    expect(state, ValueState<Posts>.loadFailed(AppError('down'), null));
  });

  test('serves cached posts when the API fails', () async {
    store.seedPosts(userId.value, [localPost()]);
    api.postsResult = Result.error(AppError('offline'));
    final repo = buildRepo();

    final state = await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    expect(state, ValueState<Posts>.loadFailed(AppError('offline'), Posts(items: [post()])));
  });

  test('drops in-memory posts-for-user on logout and leaves disk rows', () async {
    store.seedPosts(userId.value, [localPost()]);
    api.postsResult = Result.value(postsDto());
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));
    await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    users.add(const ValueState.empty());
    await pumpEventQueue();

    expect(store.clearAllCalls, 0);
    expect(await store.getPostsForUser(userId.value), [localPost()]);

    final again = repo.postsForUser(UserId.fromWire(userId.value));
    await pumpEventQueue();
    expect(again.value.value?.items, [post()]);
  });

  test('in-flight reload does not rewrite disk after logout', () async {
    final completer = api.postsCompleter = Completer<Result<PostsDto>>();
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));

    final reload = repo.reloadPostsForUser(UserId.fromWire(userId.value));
    await pumpEventQueue();
    expect(api.postsRequests, [userId]);

    users.add(const ValueState.empty());
    await pumpEventQueue();

    completer.complete(Result.value(postsDto()));
    await reload;
    await pumpEventQueue();

    expect(await store.getPostsForUser(userId.value), isEmpty);
  });

  test('ignores like patches after logout', () async {
    store.seedPosts(userId.value, [localPost()]);
    api.postsResult = Result.value(postsDto());
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));
    await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    users.add(const ValueState.empty());
    await pumpEventQueue();

    realtime.events.add(
      const LikeEventDto(targetType: LikeEventTargetType.post, targetId: '7', likesCount: 4, likedByMe: true),
    );
    await pumpEventQueue();

    final stored = await store.getPostsForUser(userId.value);
    expect(stored.single.likesCount, 0);
    expect(stored.single.likedByMe, isFalse);
  });

  test('patches a cached post when a like update arrives', () async {
    api.postsResult = Result.value(postsDto());
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));
    await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    realtime.events.add(
      const LikeEventDto(targetType: LikeEventTargetType.post, targetId: '7', likesCount: 4, likedByMe: true),
    );
    await pumpEventQueue();

    final stored = await store.getPostsForUser(userId.value);
    expect(stored.single.likesCount, 4);
    expect(stored.single.likedByMe, isTrue);
    final cached = repo.postsForUser(UserId.fromWire(userId.value)).value.value?.items.single;
    expect(cached?.likesCount, 4);
    expect(cached?.likedByMe, isTrue);
  });

  test('applies the toggle response to the cached post', () async {
    api.postsResult = Result.value(postsDto());
    api.postLikeResult = Result.value(const LikeStateDto(likesCount: 3, likedByMe: true));
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));
    await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    final result = await repo.toggleLike(PostId.fromWire('7'));

    expect(result.isError, isFalse);
    expect(api.postLikeRequests, [const PostIdDto('7')]);
    final stored = await store.getPostsForUser(userId.value);
    expect(stored.single.likesCount, 3);
    expect(stored.single.likedByMe, isTrue);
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
