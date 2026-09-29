import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/posts/data/repositories/posts_repository+impl.dart';
import 'package:app/features/posts/domain/entities/post.dart';
import 'package:app/features/posts/domain/entities/post_id.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/local_store/local_store.dart';
import 'package:app/services/backend_client/realtime/dtos/like_updated_message_dto.dart';

import '../../../../support/fakes/api_client_fake.dart';
import '../../../../support/fakes/local_store_fake.dart';
import '../../../../support/fakes/realtime_client_fake.dart';

void main() {
  late FakeApiClient api;
  late FakeLocalStore store;
  late FakeRealtimeClient realtime;
  late BehaviorSubject<ValueState<User>> users;

  setUp(() {
    api = FakeApiClient();
    store = FakeLocalStore();
    realtime = FakeRealtimeClient(api);
    users = BehaviorSubject<ValueState<User>>();
  });

  tearDown(() async {
    await realtime.dispose();
    await users.close();
    await api.dispose();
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

  test('maps an empty list', () async {
    api.postsResult = Result.value(const PostsDto());
    final repo = buildRepo();

    final state = await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    expect(state.value, const Posts(items: []));
  });

  test('surfaces an API error as a failed load', () async {
    api.postsResult = Result.error(MyError('down'));
    final repo = buildRepo();

    final state = await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    expect(state, ValueState<Posts>.loadFailed(MyError('down'), null));
  });

  test('serves cached posts when the API fails', () async {
    store.seedPosts(userId.value, [localPost()]);
    api.postsResult = Result.error(MyError('offline'));
    final repo = buildRepo();

    final state = await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    expect(state, ValueState<Posts>.loadFailed(MyError('offline'), Posts(items: [post()])));
  });

  test('clears user data on logout', () async {
    store.seedPosts(userId.value, [localPost()]);
    api.postsResult = Result.value(postsDto());
    final repo = buildRepo();
    users.add(ValueState.loaded(user()));
    await repo.reloadPostsForUser(UserId.fromWire(userId.value));

    users.add(ValueState.empty());
    await pumpEventQueue();

    expect(store.clearUserDataCalls, [userId.value]);
    expect(await store.getPostsForUser(userId.value), isEmpty);
  });

  test('patches a cached post when a like update arrives', () async {
    api.postsResult = Result.value(postsDto());
    final repo = buildRepo();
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
