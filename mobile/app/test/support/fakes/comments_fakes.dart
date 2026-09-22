import 'package:core/core.dart';

import 'package:app/features/comments/domain/entities/comments.dart';
import 'package:app/features/comments/domain/use_cases/observe_comments_for_post.dart';
import 'package:app/features/comments/domain/use_cases/reload_comments_for_post.dart';
import 'package:app/features/posts/posts.dart';

class FakeObserveCommentsForPostUseCase implements ObserveCommentsForPostUseCase {
  FakeObserveCommentsForPostUseCase([ValueState<Comments>? initial])
    : subject = BehaviorSubject<ValueState<Comments>>.seeded(
        initial ?? ValueState.loaded(const Comments(items: [])),
        sync: true,
      );

  final BehaviorSubject<ValueState<Comments>> subject;
  final postIds = <PostId>[];

  @override
  ValueStream<ValueState<Comments>> call(PostId postId) {
    postIds.add(postId);
    return subject.stream;
  }
}

class FakeReloadCommentsForPostUseCase implements ReloadCommentsForPostUseCase {
  FakeReloadCommentsForPostUseCase([Future<ValueState<Comments>>? result])
    : result = result ?? Future.value(ValueState.loaded(const Comments(items: [])));

  var calls = 0;
  final postIds = <PostId>[];
  Future<ValueState<Comments>> result;

  @override
  Future<ValueState<Comments>> call(PostId postId) {
    calls += 1;
    postIds.add(postId);
    return result;
  }
}
