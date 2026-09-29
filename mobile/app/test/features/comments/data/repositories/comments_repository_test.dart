import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/features/comments/data/repositories/comments_repository+impl.dart';
import 'package:app/features/comments/domain/entities/comment.dart';
import 'package:app/features/comments/domain/entities/comment_id.dart';
import 'package:app/features/comments/domain/entities/comments.dart';
import 'package:app/features/posts/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/local_store/local_store.dart';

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

  CommentsRepositoryImpl buildRepo() =>
      CommentsRepositoryImpl(api, store, realtime, _ScriptedObserveMyUserUseCase(users));

  const postId = PostIdDto('12');
  final domainPostId = PostId.fromWire(postId.value);

  test('maps comment fields and forwards the post id', () async {
    api.commentsResult = Result.value(
      CommentsDto(
        comments: [
          CommentDto(
            id: const CommentIdDto('4'),
            body: 'Nice',
            postId: postId,
            userId: const UserIdDto('9'),
            username: 'ada',
          ),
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
    api.commentsResult = Result.error(MyError('down'));

    final state = await buildRepo().reloadCommentsForPost(PostId.fromWire('3'));

    expect(state, ValueState<Comments>.loadFailed(MyError('down'), null));
  });

  test('serves cached comments when the API fails', () async {
    store.seedComments(postId.value, [
      const LocalCommentDto(id: '4', postId: '12', userId: '9', body: 'Nice', username: 'ada'),
    ]);
    api.commentsResult = Result.error(MyError('offline'));

    final repo = buildRepo();
    // Attach watch so seed is observed.
    final _ = repo.commentsForPost(domainPostId);
    await pumpEventQueue();

    final state = await repo.reloadCommentsForPost(domainPostId);

    expect(
      state,
      ValueState<Comments>.loadFailed(
        MyError('offline'),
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

  test('clears in-memory sessions on sign-out', () async {
    api.commentsResult = Result.value(
      CommentsDto(
        comments: [
          CommentDto(
            id: const CommentIdDto('4'),
            body: 'Nice',
            postId: postId,
            userId: const UserIdDto('9'),
            username: 'ada',
          ),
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

    users.add(ValueState.empty());
    await pumpEventQueue();

    // New session after logout — previous ValueState stream is closed/replaced.
    final afterSignOut = repo.commentsForPost(domainPostId);
    expect(identical(beforeSignOut, afterSignOut), isFalse);
    expect(afterSignOut.value.hasValue, isFalse);
  });
}

class _ScriptedObserveMyUserUseCase implements ObserveMyUserUseCase {
  _ScriptedObserveMyUserUseCase(this.users);

  final ValueStream<ValueState<User>> users;

  @override
  ValueStream<ValueState<User>> call() => users;
}
