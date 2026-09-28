import 'package:core/core.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/domain/entities/post_id.dart';
import 'package:app/features/posts/domain/entities/posts.dart';
import 'package:app/features/posts/domain/use_cases/observe_posts_for_user.dart';
import 'package:app/features/posts/domain/use_cases/reload_posts_for_user.dart';
import 'package:app/features/posts/domain/use_cases/subscribe_to_user_post_likes.dart';
import 'package:app/features/posts/domain/use_cases/toggle_post_like.dart';
import 'package:app/features/posts/domain/use_cases/unsubscribe_from_user_post_likes.dart';
import 'package:app/features/users/users.dart';
import 'package:app/navigation/routes/post_comments+riverpod.dart';
import 'package:app/navigation/routes/post_comments.dart';

import '../recording_navigation.dart';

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

class RecordingPostCommentsRoute extends PostCommentsRoute with RecordingNavigation {}

class RecordingPostCommentsRiverpodRoute extends PostCommentsRiverpodRoute with RecordingNavigation {}
