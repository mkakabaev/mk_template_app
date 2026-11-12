import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:core/core.dart';
import 'package:posts/posts.dart';
import 'package:users/users.dart';

import '../../../../di/di.dart';
import '../../../domain/entities/comment_id.dart';
import '../../../domain/entities/comments.dart';
import '../../../domain/use_cases/observe_comments_for_post.dart';
import '../../../domain/use_cases/reload_comments_for_post.dart';
import '../../../domain/use_cases/toggle_comment_like.dart';

part 'provider.g.dart';

@riverpod
Stream<UserId?> myUserId(Ref _) {
  return getIt<ObserveMyUserUseCase>()().map((state) => state.value?.id);
}

@riverpod
class CommentsForPost() extends _$CommentsForPost {
  final ObserveCommentsForPostUseCase _observeCommentsForPost = getIt();
  final ReloadCommentsForPostUseCase _reloadCommentsForPost = getIt();
  final ToggleCommentLikeUseCase _toggleCommentLike = getIt();

  @override
  Stream<ValueState<Comments>> build(PostId postId) {
    return _observeCommentsForPost(postId);
  }

  Future<void> reload() => _reloadCommentsForPost(postId);

  FutureResult<void> toggleLike(CommentId commentId) => _toggleCommentLike(commentId);
}
