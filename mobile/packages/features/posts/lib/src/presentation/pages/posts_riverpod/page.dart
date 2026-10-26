import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';
import 'package:users/users.dart';

import '../../../domain/entities/post.dart';
import '../../../domain/entities/posts.dart';
import '../../shared/post_tile.dart';
import '../../shared/user_post_likes_subscription.dart';

import 'provider.dart';

class PostsPageRiverpod extends RiverpodPage {
  final UserId? userId;

  const PostsPageRiverpod({super.key, super.host, this.userId});

  @override
  RiverpodPageState<PostsPageRiverpod> createState() => _PostsPageRiverpodState();
}

class _PostsPageRiverpodState extends RiverpodPageState<PostsPageRiverpod> {
  var _requestedInitialReload = false;

  PostsForUser _notifier(UserId userId) => ref.read(postsForUserProvider(userId).notifier);

  @override
  Widget buildPage(BuildContext context) {
    final userId = ref.watch(resolvedPostsUserIdProvider(widget.userId));
    if (userId == null) {
      assert(false, 'userId is null');
      return const SizedBox.shrink();
    }

    final provider = postsForUserProvider(userId);
    ref.listen(provider, (_, next) {
      if (next case AsyncData(value: ValueStateLoadFailed(:final error, value: final posts)) when posts != null) {
        host.showError(error);
      }
    });

    final asyncPosts = ref.watch(provider);
    if (!_requestedInitialReload && asyncPosts.hasValue) {
      _requestedInitialReload = true;
      final posts = asyncPosts.requireValue;
      if (posts.isEmpty || posts.error != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }
          unawaited(_reload(userId));
        });
      }
    }

    final avatarUrl = ref.watch(postsUserAvatarUrlProvider(userId)).value;
    return UserPostLikesSubscription(
      userId: userId,
      child: Scaffold(
        appBar: ComparisonAppBar.riverpod(title: _PostsAppBarTitle(imageUrl: avatarUrl)),
        body: _buildBody(context, asyncPosts, userId),
      ),
    );
  }

  Future<void> _toggleLike(UserId userId, Post post) async {
    final result = await _notifier(userId).toggleLike(post.id);
    if (result.isError) {
      host.showError(result.requiredError);
    }
  }

  Future<void> _reload(UserId userId) async {
    host.hideErrors();
    await _notifier(userId).reload();
  }

  void _openComments(UserId userId, Post post) {
    _notifier(userId).openComments(post.id);
  }

  bool _canLike(UserId userId, Post post) => post.userId != userId;

  Widget _buildBody(BuildContext context, AsyncValue<ValueState<Posts>> asyncPosts, UserId userId) {
    var error = asyncPosts.asError?.appError;

    if (asyncPosts.value case ValueState(value: final posts, error: final e)) {
      if (posts != null) {
        return _buildPosts(context, posts, userId);
      }
      if (e != null) {
        error = e;
      }
    }

    if (error != null) {
      return ErrorPlate(error: error, onRetry: () => _reload(userId));
    }

    return const LoadingPlate();
  }

  Widget _buildPosts(BuildContext _, Posts posts, UserId userId) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: () => _reload(userId),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverList.separated(
            itemCount: posts.items.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (_, index) {
              final item = posts.items[index];
              return PostTile(
                post: item,
                onTap: () => _openComments(userId, item),
                onLike: _canLike(userId, item) ? () => unawaited(_toggleLike(userId, item)) : null,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PostsAppBarTitle extends StatelessWidget {
  final String? imageUrl;

  const _PostsAppBarTitle({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: .min,
      children: [
        UserAvatar(imageUrl: imageUrl, radius: 16),
        const SizedBox(width: 12),
        Text(context.l10n.posts),
      ],
    );
  }
}
