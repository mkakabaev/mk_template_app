import 'package:comments/comments.dart';
import 'package:comments/di/di.dart';
import 'package:core/core.dart';
import 'package:posts/posts.dart';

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

class RecordingSwitchToCommentsRiverpod implements SwitchToCommentsRiverpod {
  final postIds = <PostId>[];

  @override
  void push({required PostId postId}) {
    postIds.add(postId);
  }
}

void registerIdleCommentLikeUseCases() {
  getIt
    ..registerSingleton<SubscribeToPostCommentLikesUseCase>(FakeSubscribeToPostCommentLikesUseCase())
    ..registerSingleton<UnsubscribeFromPostCommentLikesUseCase>(FakeUnsubscribeFromPostCommentLikesUseCase())
    ..registerSingleton<ToggleCommentLikeUseCase>(FakeToggleCommentLikeUseCase());
}
