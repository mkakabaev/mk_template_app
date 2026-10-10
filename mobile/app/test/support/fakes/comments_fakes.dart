import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/features/comments/domain/entities/comment_id.dart';
import 'package:app/features/comments/domain/entities/comments.dart';
import 'package:app/features/comments/domain/use_cases/observe_comments_for_post.dart';
import 'package:app/features/comments/domain/use_cases/reload_comments_for_post.dart';
import 'package:app/features/comments/domain/use_cases/subscribe_to_post_comment_likes.dart';
import 'package:app/features/comments/domain/use_cases/toggle_comment_like.dart';
import 'package:app/features/comments/domain/use_cases/unsubscribe_from_post_comment_likes.dart';
import 'package:app/features/posts/posts.dart';

class FakeObserveCommentsForPostUseCase implements ObserveCommentsForPostUseCase {
  FakeObserveCommentsForPostUseCase([ValueState<Comments>? initial])
    : subject = BehaviorSubject<ValueState<Comments>>.seeded(
        initial ?? const ValueState.loaded(Comments(items: [])),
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
    : result = result ?? Future.value(const ValueState.loaded(Comments(items: [])));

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

class FakeSubscribeToPostCommentLikesUseCase implements SubscribeToPostCommentLikesUseCase {
  var calls = <PostId>[];

  @override
  void call(PostId postId) {
    calls.add(postId);
  }
}

class FakeUnsubscribeFromPostCommentLikesUseCase implements UnsubscribeFromPostCommentLikesUseCase {
  var calls = <PostId>[];

  @override
  void call(PostId postId) {
    calls.add(postId);
  }
}

class FakeToggleCommentLikeUseCase implements ToggleCommentLikeUseCase {
  @override
  FutureResult<void> call(CommentId commentId) async => Result.value(null);
}

void registerIdleCommentLikeUseCases() {
  getIt
    ..registerSingleton<SubscribeToPostCommentLikesUseCase>(FakeSubscribeToPostCommentLikesUseCase())
    ..registerSingleton<UnsubscribeFromPostCommentLikesUseCase>(FakeUnsubscribeFromPostCommentLikesUseCase())
    ..registerSingleton<ToggleCommentLikeUseCase>(FakeToggleCommentLikeUseCase());
}
