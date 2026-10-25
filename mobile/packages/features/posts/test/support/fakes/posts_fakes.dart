import 'package:core/core.dart';
import 'package:posts/di/di.dart';
import 'package:posts/posts.dart';
import 'package:users/users.dart';

class FakeObservePostsForUserUseCase implements ObservePostsForUserUseCase {
  FakeObservePostsForUserUseCase(this.posts);

  final ValueStream<ValueState<Posts>> posts;
  final userIds = <UserId>[];

  @override
  ValueStream<ValueState<Posts>> call(UserId userId) {
    userIds.add(userId);
    return posts;
  }
}

class FakeReloadPostsForUserUseCase implements ReloadPostsForUserUseCase {
  FakeReloadPostsForUserUseCase(this.result);

  var calls = 0;
  UserId? lastUserId;
  Future<ValueState<Posts>> result;

  @override
  Future<ValueState<Posts>> call(UserId userId) {
    calls += 1;
    lastUserId = userId;
    return result;
  }
}

class FakeSubscribeToUserPostLikesUseCase implements SubscribeToUserPostLikesUseCase {
  var calls = <UserId>[];

  @override
  void call(UserId userId) {
    calls.add(userId);
  }
}

class FakeUnsubscribeFromUserPostLikesUseCase implements UnsubscribeFromUserPostLikesUseCase {
  var calls = <UserId>[];

  @override
  void call(UserId userId) {
    calls.add(userId);
  }
}

class FakeTogglePostLikeUseCase implements TogglePostLikeUseCase {
  @override
  FutureResult<void> call(PostId postId) async => Result.value(null);
}

void registerIdlePostLikeUseCases() {
  getIt
    ..registerSingleton<SubscribeToUserPostLikesUseCase>(FakeSubscribeToUserPostLikesUseCase())
    ..registerSingleton<UnsubscribeFromUserPostLikesUseCase>(FakeUnsubscribeFromUserPostLikesUseCase())
    ..registerSingleton<TogglePostLikeUseCase>(FakeTogglePostLikeUseCase());
}

class RecordingOpenPostComments implements OpenPostComments {
  final postIds = <PostId>[];

  @override
  void push({required PostId postId}) {
    postIds.add(postId);
  }
}

class RecordingSwitchToPostCommentsRiverpod implements SwitchToPostCommentsRiverpod {
  final postIds = <PostId>[];

  @override
  void push({required PostId postId}) {
    postIds.add(postId);
  }
}
