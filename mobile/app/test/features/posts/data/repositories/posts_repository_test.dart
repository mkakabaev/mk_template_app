import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/posts/data/repositories/posts_repository+impl.dart';
import 'package:app/features/posts/domain/entities/post.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/api_client/api_client.dart';

import '../../../../support/fakes/api_client_fake.dart';

void main() {
  late FakeApiClient api;
  late BehaviorSubject<ValueState<User>> users;

  setUp(() {
    api = FakeApiClient();
    users = BehaviorSubject<ValueState<User>>();
  });

  tearDown(() async {
    await users.close();
    await api.close();
  });

  PostsRepositoryImpl buildRepo() => PostsRepositoryImpl(api, _ScriptedGetMyUserUseCase(users));

  const userId = UserIdDto(3);

  User user() => User(id: UserId.fromWire(userId.value), username: 'ada', firstName: 'Ada', lastName: 'Lovelace');

  Post post() => Post(
    id: 7,
    userId: UserId.fromWire(userId.value),
    title: 'Hello',
    body: 'Body',
    tags: const ['dart'],
    commentsCount: 2,
  );

  PostsDto postsDto() => PostsDto(
    posts: [
      PostDto(id: 7, title: 'Hello', body: 'Body', userId: userId, tags: const ['dart'], commentsCount: 2),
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
}

class _ScriptedGetMyUserUseCase implements GetMyUserUseCase {
  _ScriptedGetMyUserUseCase(this.users);

  final ValueStream<ValueState<User>> users;

  @override
  ValueStream<ValueState<User>> call() => users;
}
