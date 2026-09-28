import 'dart:async';

import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/presentation/shared/user_avatar.dart';
import 'package:app/features/users/users.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/routes/posts+riverpod.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_posts_for_user.dart';
import '../../../domain/use_cases/reload_posts_for_user.dart';
import '../../shared/post_tile.dart';
import '../../shared/user_post_likes_subscription.dart';

import 'bloc.dart';

class PostsPage extends StatefulWidget {
  final UserId? userId;

  const PostsPage({super.key, this.userId});

  @override
  State createState() => _PostsPageState();
}

class _PostsPageState extends PageState<PostsPage, PostsPageBloc, PostsPageBlocState> {
  @override
  PostsPageBloc createBloc() => PostsPageBloc(
    host,
    userId: widget.userId ?? getIt<GetMyUserUseCase>()()?.id,
    observePostsForUser: getIt<ObservePostsForUserUseCase>(),
    reloadPostsForUser: getIt<ReloadPostsForUserUseCase>(),
    observeUser: getIt<ObserveUserUseCase>(),
  );

  @override
  Widget buildPage(BuildContext context) {
    final blocState = bloc.state;

    final userId = blocState.userId;
    if (userId == null) {
      return const SizedBox.shrink();
    }

    final title = _PostsAppBarTitle(imageUrl: blocState.avatarUrl);
    return UserPostLikesSubscription(
      userId: userId,
      child: Scaffold(
        appBar: ComparisonAppBar.bloc(
          title: title,
          onOpenRiverpod: () => getIt<PostsRiverpodRoute>().push(userId: userId),
        ),
        body: _buildBody(context, blocState),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PostsPageBlocState blocState) {
    final ValueState(value: posts, :error) = blocState.posts;

    if (posts != null) {
      return _buildPosts(context, blocState, posts);
    }

    if (error != null) {
      return MyErrorWidget(error: error, onRetry: bloc.reloadPosts);
    }

    return const MyLoadingWidget();
  }

  Widget _buildPosts(BuildContext context, PostsPageBlocState blocState, Posts posts) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: bloc.reloadPosts,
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
                onTap: () => bloc.openComments(item),
                onLike: blocState.canLike(item) ? () => unawaited(bloc.toggleLike(item)) : null,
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
