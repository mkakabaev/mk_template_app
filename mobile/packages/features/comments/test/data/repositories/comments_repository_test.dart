import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:backend_client/src/api_client/api_client.dart';
import 'package:backend_client/testing.dart';
import 'package:comments/comments.dart';
import 'package:comments/src/data/repositories/comments_repository_impl.dart';
import 'package:core/core.dart';
import 'package:local_store/local_store.dart';
import 'package:local_store/testing.dart';
import 'package:posts/posts.dart';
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

  CommentsRepositoryImpl buildRepo() =>
      CommentsRepositoryImpl(api, store, realtime, _ScriptedObserveMyUserUseCase(users));

  const postId = PostIdDto('12');
  final domainPostId = PostId.fromWire(postId.value);

  test('maps comment fields and forwards the post id', () async {
    api.commentsResult = Result.value(
      const CommentsDto(
        comments: [
          CommentDto(id: CommentIdDto('4'), body: 'Nice', postId: postId, userId: UserIdDto('9'), username: 'ada'),
        ],
      ),
    );

    final state = await buildRepo().reloadCommentsForPost(domainPostId);

    expect(api.commentRequests, [postId]);
    expect(
      state,
      ValueState<Comments>.loaded(
        Comments(
          items: [
            Comment(
              id: CommentId.fromWire('4'),
              body: 'Nice',
              postId: domainPostId,
              userId: UserId.fromWire('9'),
              username: 'ada',
            ),
          ],
        ),
      ),
    );
    expect(await store.getCommentsForPost(postId.value), [
      const LocalCommentDto(id: '4', postId: '12', userId: '9', body: 'Nice', username: 'ada'),
    ]);
  });

  test('maps an empty list', () async {
    api.commentsResult = Result.value(const CommentsDto());

    final state = await buildRepo().reloadCommentsForPost(PostId.fromWire('1'));

    expect(state.value, const Comments(items: []));
  });

  test('passes an API error through without mapping', () async {
    api.commentsResult = Result.error(AppError('down'));

    final state = await buildRepo().reloadCommentsForPost(PostId.fromWire('3'));

    expect(state, ValueState<Comments>.loadFailed(AppError('down'), null));
  });

  test('serves cached comments when the API fails', () async {
    store.seedComments(postId.value, [
      const LocalCommentDto(id: '4', postId: '12', userId: '9', body: 'Nice', username: 'ada'),
    ]);
    api.commentsResult = Result.error(AppError('offline'));

    final repo = buildRepo();
    // Attach watch so seed is observed.
    final _ = repo.commentsForPost(domainPostId);
    await pumpEventQueue();

    final state = await repo.reloadCommentsForPost(domainPostId);

    expect(
      state,
      ValueState<Comments>.loadFailed(
        AppError('offline'),
        Comments(
          items: [
            Comment(
              id: CommentId.fromWire('4'),
              body: 'Nice',
              postId: domainPostId,
              userId: UserId.fromWire('9'),
              username: 'ada',
            ),
          ],
        ),
      ),
    );
  });

  test('clears in-memory comments-for-post on sign-out', () async {
    api.commentsResult = Result.value(
      const CommentsDto(
        comments: [
          CommentDto(id: CommentIdDto('4'), body: 'Nice', postId: postId, userId: UserIdDto('9'), username: 'ada'),
        ],
      ),
    );
    final repo = buildRepo();
    users.add(
      ValueState.loaded(User(id: UserId.fromWire('9'), username: 'ada', firstName: 'Ada', lastName: 'Lovelace')),
    );
    await repo.reloadCommentsForPost(domainPostId);
    final beforeSignOut = repo.commentsForPost(domainPostId);
    expect(beforeSignOut.value.hasValue, isTrue);

    users.add(const ValueState.empty());
    await pumpEventQueue();

    // New entry after logout — previous ValueState stream is closed/replaced.
    final afterSignOut = repo.commentsForPost(domainPostId);
    expect(identical(beforeSignOut, afterSignOut), isFalse);
    expect(afterSignOut.value.hasValue, isFalse);
  });

  test('in-flight reload does not rewrite disk after sign-out', () async {
    final completer = api.commentsCompleter = Completer<Result<CommentsDto>>();
    final repo = buildRepo();
    users.add(
      ValueState.loaded(User(id: UserId.fromWire('9'), username: 'ada', firstName: 'Ada', lastName: 'Lovelace')),
    );

    final reload = repo.reloadCommentsForPost(domainPostId);
    await pumpEventQueue();
    expect(api.commentRequests, [postId]);

    users.add(const ValueState.empty());
    await pumpEventQueue();

    completer.complete(
      Result.value(
        const CommentsDto(
          comments: [
            CommentDto(id: CommentIdDto('4'), body: 'Nice', postId: postId, userId: UserIdDto('9'), username: 'ada'),
          ],
        ),
      ),
    );
    await reload;
    await pumpEventQueue();

    expect(await store.getCommentsForPost(postId.value), isEmpty);
  });
}

class _ScriptedObserveMyUserUseCase implements ObserveMyUserUseCase {
  _ScriptedObserveMyUserUseCase(this.users);

  final ValueStream<ValueState<User>> users;

  @override
  ValueStream<ValueState<User>> call() => users;
}
