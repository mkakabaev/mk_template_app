import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:core/core.dart';
import 'package:users/users.dart';

import '../../../../di/di.dart';
import '../../../domain/entities/post_id.dart';
import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_posts_for_user.dart';
import '../../../domain/use_cases/reload_posts_for_user.dart';
import '../../../domain/use_cases/toggle_post_like.dart';
import '../../../navigation_ports.dart';

part 'provider.g.dart';

@riverpod
(UserId?, bool itsMe) resolvedPostsUserId(Ref _, UserId? userId) {
  final myUserId = getIt<GetMyUserUseCase>()()?.id;
  final resolvedUserId = userId ?? myUserId;
  final itsMe = myUserId != null && resolvedUserId == myUserId;
  return (resolvedUserId, itsMe);
}

@riverpod
Stream<String?> postsUserAvatarUrl(Ref _, UserId userId) {
  return getIt<ObserveUserUseCase>()(userId).map((state) => state.value?.imageUrl);
}

@riverpod
class PostsForUser extends _$PostsForUser {
  final ObservePostsForUserUseCase _observePostsForUser = getIt();
  final ReloadPostsForUserUseCase _reloadPostsForUser = getIt();
  final TogglePostLikeUseCase _togglePostLike = getIt();
  final OpenPostCommentsRiverpod _openPostComments = getIt();

  @override
  Stream<ValueState<Posts>> build(UserId userId) => _observePostsForUser(userId);

  Future<void> reload() => _reloadPostsForUser(userId);

  FutureResult<void> toggleLike(PostId postId) => _togglePostLike(postId);

  void openComments(PostId postId) => _openPostComments.push(postId: postId);
}
