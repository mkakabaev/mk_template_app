import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';
import 'package:app/features/users/users_ui.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/routes/post_comments+riverpod.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/post.dart';
import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_posts_for_user.dart';
import '../../../domain/use_cases/toggle_post_like.dart';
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
  UserId? _userId;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    
    final userId = _userId = widget.userId ?? getIt<GetMyUserUseCase>()()?.id;
    if (userId == null) {
      assert(false, 'userId is null');
      return;
    }

    final userStream = getIt<ObserveUserUseCase>()(userId);
    _avatarUrl = userStream.value.value?.imageUrl;
    disposeBag.subscriptions <<
        userStream.listen((userState) {
          final imageUrl = userState.value?.imageUrl;
          if (!mounted || imageUrl == _avatarUrl) {
            return;
          }
          setState(() => _avatarUrl = imageUrl);
        });

    final posts = getIt<ObservePostsForUserUseCase>()(userId).value;
    if (posts.isEmpty || posts.error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        unawaited(_reload());
      });
    }
  }

  @override
  Widget buildPage(BuildContext context) {
    final userId = _userId;
    if (userId == null) {
      return const SizedBox.shrink();
    }

    final provider = postsForUserProvider(userId);
    ref.listen(provider, (_, next) {
      if (next case AsyncData(value: ValueStateLoadFailed(:final error, value: final posts)) when posts != null) {
        host.showError(error);
      }
    });

    final asyncPosts = ref.watch(provider);
    return UserPostLikesSubscription(
      userId: userId,
      child: Scaffold(
        appBar: ComparisonAppBar.riverpod(title: _PostsAppBarTitle(imageUrl: _avatarUrl)),
        body: _buildBody(context, asyncPosts),
      ),
    );
  }

  Future<void> _toggleLike(Post post) async {
    final result = await getIt<TogglePostLikeUseCase>()(post.id);
    if (result.isError) {
      host.showError(result.requiredError);
    }
  }

  Future<void> _reload() async {
    final userId = _userId;
    if (userId == null) {
      assert(false, 'userId is null');
      return;
    }

    host.hideErrors();
    await ref.read(postsForUserProvider(userId).notifier).reload();
  }

  void _openComments(Post post) {
    getIt<PostCommentsRiverpodRoute>().push(postId: post.id);
  }

  bool _canLike(Post post) => _userId != null && post.userId != _userId;

  Widget _buildBody(BuildContext context, AsyncValue<ValueState<Posts>> asyncPosts) {
    var error = asyncPosts.asError?.myError;

    if (asyncPosts.value case ValueState(value: final posts, error: final e)) {
      if (posts != null) {
        return _buildPosts(context, posts);
      }
      if (e != null) {
        error = e;
      }
    }

    if (error != null) {
      return MyErrorWidget(error: error, onRetry: _reload);
    }

    return const MyLoadingWidget();
  }

  Widget _buildPosts(BuildContext _, Posts posts) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: _reload,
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
                onTap: () => _openComments(item),
                onLike: _canLike(item) ? () => unawaited(_toggleLike(item)) : null,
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
