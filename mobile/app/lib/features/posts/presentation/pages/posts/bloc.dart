import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:equatable/equatable.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';
import 'package:app/navigation/routes/post_comments.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/post.dart';
import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_posts_for_user.dart';
import '../../../domain/use_cases/reload_posts_for_user.dart';
import '../../../domain/use_cases/toggle_post_like.dart';

@immutable
final class PostsPageBlocState extends Equatable {
  final ValueState<Posts> posts;
  final String? avatarUrl;
  final UserId? userId;

  const PostsPageBlocState({required this.posts, required this.avatarUrl, required this.userId});

  PostsPageBlocState copyWith({ValueState<Posts>? posts, CWValue<String>? avatarUrl}) {
    return PostsPageBlocState(
      posts: posts ?? this.posts,
      avatarUrl: CWValue.resolve(avatarUrl, this.avatarUrl),
      userId: userId,
    );
  }

  bool canLike(Post post) => userId != null && post.userId != userId;

  @override
  List<Object?> get props => [posts, avatarUrl, userId];
}

class PostsPageBloc extends PageBloc<PostsPageBlocState> {
  final ObservePostsForUserUseCase _observePostsForUser;
  final ReloadPostsForUserUseCase _reloadPostsForUser;
  final ObserveUserUseCase _observeUser;

  factory PostsPageBloc(
    PageHost pageHost, {
    required UserId? userId,
    required ObservePostsForUserUseCase observePostsForUser,
    required ReloadPostsForUserUseCase reloadPostsForUser,
    required ObserveUserUseCase observeUser,
  }) {
    return PostsPageBloc._(
      PostsPageBlocState(posts: const ValueState.empty(), avatarUrl: null, userId: userId),
      pageHost,
      observePostsForUser,
      reloadPostsForUser,
      observeUser,
    );
  }

  PostsPageBloc._(
    super.initialState,
    super.pageHost,
    this._observePostsForUser,
    this._reloadPostsForUser,
    this._observeUser,
  ) {
    final userId = state.userId;
    if (userId == null) {
      return;
    }

    final postsStream = _observePostsForUser(userId);
    final posts = postsStream.value;
    if (posts.isEmpty || posts.error != null) {
      unawaited(reloadPosts());
    }

    disposeBag.subscriptions <<
        postsStream.listen((value) {
          if (value case ValueStateLoadFailed(:final error, value: final postItems) when postItems != null) {
            pageHost.showError(error);
          }

          emitSafe(state.copyWith(posts: value));
        });

    disposeBag.subscriptions <<
        _observeUser(userId).listen((userState) {
          emitSafe(state.copyWith(avatarUrl: CWValue(userState.value?.imageUrl)));
        });
  }

  Future<void> reloadPosts() async {
    final userId = state.userId;
    if (userId == null) {
      assert(false, 'userId is null');
      return;
    }

    pageHost.hideErrors();
    final _ = await _reloadPostsForUser(userId);
  }

  void openComments(Post post) {
    getIt<PostCommentsRoute>().push(postId: post.id);
  }

  Future<void> toggleLike(Post post) async {
    final result = await getIt<TogglePostLikeUseCase>()(post.id);
    if (result.isError) {
      pageHost.showError(result.requiredError);
    }
  }
}
