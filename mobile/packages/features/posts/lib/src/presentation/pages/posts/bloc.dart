import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:mk_kit/mk_kit.dart';

import 'package:core/core.dart';
import 'package:ui/ui.dart';
import 'package:users/users.dart';

import '../../../domain/entities/post.dart';
import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_posts_for_user.dart';
import '../../../domain/use_cases/reload_posts_for_user.dart';
import '../../../domain/use_cases/toggle_post_like.dart';
import '../../../navigation_ports.dart';

@immutable
final class PostsPageBlocState extends Equatable {
  final ValueState<Posts> posts;
  final String? avatarUrl;
  final UserId? userId;
  final bool areMyPosts;

  const PostsPageBlocState({
    required this.posts,
    required this.avatarUrl,
    required this.userId,
    required this.areMyPosts,
  });

  PostsPageBlocState copyWith({ValueState<Posts>? posts, CWValue<String>? avatarUrl}) {
    return PostsPageBlocState(
      posts: posts ?? this.posts,
      avatarUrl: CWValue.resolve(avatarUrl, this.avatarUrl),
      userId: userId,
      areMyPosts: areMyPosts,
    );
  }

  bool canLike(Post post) => !areMyPosts && post.userId == userId;

  @override
  List<Object?> get props => [posts, avatarUrl, userId, areMyPosts];
}

class PostsPageBloc extends PageBloc<PostsPageBlocState> {
  final ObservePostsForUserUseCase _observePostsForUser;
  final ReloadPostsForUserUseCase _reloadPostsForUser;
  final ObserveUserUseCase _observeUser;
  final TogglePostLikeUseCase _togglePostLike;
  final OpenPostComments _openPostComments;

  factory PostsPageBloc(
    PageHost pageHost, {
    required UserId? userId,
    required GetMyUserUseCase getMyUser,
    required ObservePostsForUserUseCase observePostsForUser,
    required ReloadPostsForUserUseCase reloadPostsForUser,
    required ObserveUserUseCase observeUser,
    required TogglePostLikeUseCase togglePostLike,
    required OpenPostComments openPostComments,
  }) {
    final myUserId = getMyUser()?.id;
    final resolvedUserId = userId ?? myUserId;
    return PostsPageBloc._(
      PostsPageBlocState(
        posts: const ValueState.empty(),
        avatarUrl: null,
        userId: resolvedUserId,
        areMyPosts: myUserId != null && resolvedUserId == myUserId,
      ),
      pageHost,
      observePostsForUser,
      reloadPostsForUser,
      observeUser,
      togglePostLike,
      openPostComments,
    );
  }

  PostsPageBloc._(
    super.initialState,
    super.pageHost,
    this._observePostsForUser,
    this._reloadPostsForUser,
    this._observeUser,
    this._togglePostLike,
    this._openPostComments,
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
    await _reloadPostsForUser(userId);
  }

  void openComments(Post post) {
    _openPostComments.push(postId: post.id);
  }

  Future<void> toggleLike(Post post) async {
    final result = await _togglePostLike(post.id);
    if (result.isError) {
      pageHost.showError(result.requiredError);
    }
  }
}
