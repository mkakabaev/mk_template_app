import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:core/core.dart';
import 'package:posts/posts.dart';
import 'package:ui/ui.dart';
import 'package:users/users.dart';

import '../../../domain/entities/comment.dart';
import '../../../domain/entities/comments.dart';
import '../../../domain/use_cases/observe_comments_for_post.dart';
import '../../../domain/use_cases/reload_comments_for_post.dart';
import '../../../domain/use_cases/toggle_comment_like.dart';

@immutable
final class PostCommentsPageBlocState extends Equatable {
  final ValueState<Comments> comments;
  final PostId postId;
  final UserId? myUserId;

  const PostCommentsPageBlocState({required this.comments, required this.postId, required this.myUserId});

  PostCommentsPageBlocState copyWith({ValueState<Comments>? comments}) {
    return PostCommentsPageBlocState(comments: comments ?? this.comments, postId: postId, myUserId: myUserId);
  }

  bool canLike(Comment comment) => myUserId != null && comment.userId != myUserId;

  @override
  List<Object?> get props => [comments, postId, myUserId];
}

class PostCommentsPageBloc extends PageBloc<PostCommentsPageBlocState> {
  final ObserveCommentsForPostUseCase _observeCommentsForPost;
  final ReloadCommentsForPostUseCase _reloadCommentsForPost;
  final ToggleCommentLikeUseCase _toggleCommentLike;

  factory PostCommentsPageBloc(
    PageHost pageHost, {
    required PostId postId,
    required GetMyUserUseCase getMyUser,
    required ObserveCommentsForPostUseCase observeCommentsForPost,
    required ReloadCommentsForPostUseCase reloadCommentsForPost,
    required ToggleCommentLikeUseCase toggleCommentLike,
  }) {
    return PostCommentsPageBloc._(
      PostCommentsPageBlocState(comments: const ValueState.empty(), postId: postId, myUserId: getMyUser()?.id),
      pageHost,
      observeCommentsForPost,
      reloadCommentsForPost,
      toggleCommentLike,
    );
  }

  PostCommentsPageBloc._(
    super.initialState,
    super.pageHost,
    this._observeCommentsForPost,
    this._reloadCommentsForPost,
    this._toggleCommentLike,
  ) {
    final commentsStream = _observeCommentsForPost(state.postId);

    disposeBag.subscriptions <<
        commentsStream.listen((value) {
          if (value case ValueStateLoadFailed(:final error, value: final items) when items != null) {
            pageHost.showError(error);
          }
          emit(state.copyWith(comments: value));
        });
  }

  Future<void> reloadComments() async {
    pageHost.hideErrors();
    await _reloadCommentsForPost(state.postId);
  }

  Future<void> toggleLike(Comment comment) async {
    final result = await _toggleCommentLike(comment.id);
    if (result.isError) {
      pageHost.showError(result.requiredError);
    }
  }
}
