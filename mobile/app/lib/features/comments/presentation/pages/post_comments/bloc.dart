import 'package:equatable/equatable.dart';

import 'package:app/features/posts/posts.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/comments.dart';
import '../../../domain/use_cases/observe_comments_for_post.dart';
import '../../../domain/use_cases/reload_comments_for_post.dart';

class PostCommentsPageBlocState extends Equatable {
  final ValueState<Comments> comments;

  const PostCommentsPageBlocState({required this.comments});

  PostCommentsPageBlocState copyWith({ValueState<Comments>? comments}) {
    return PostCommentsPageBlocState(comments: comments ?? this.comments);
  }

  @override
  List<Object> get props => [comments];
}

class PostCommentsPageBloc extends PageBloc<PostCommentsPageBlocState> {
  final PostId postId;
  final ObserveCommentsForPostUseCase _observeCommentsForPost;
  final ReloadCommentsForPostUseCase _reloadCommentsForPost;

  factory PostCommentsPageBloc(
    PageHost pageHost, {
    required PostId postId,
    required ObserveCommentsForPostUseCase observeCommentsForPost,
    required ReloadCommentsForPostUseCase reloadCommentsForPost,
  }) {
    return PostCommentsPageBloc._(
      PostCommentsPageBlocState(comments: ValueState.empty()),
      pageHost,
      postId,
      observeCommentsForPost,
      reloadCommentsForPost,
    );
  }

  PostCommentsPageBloc._(
    super.initialState,
    super.pageHost,
    this.postId,
    this._observeCommentsForPost,
    this._reloadCommentsForPost,
  ) {
    final commentsStream = _observeCommentsForPost(postId);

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
    final _ = await _reloadCommentsForPost(postId);
  }
}
