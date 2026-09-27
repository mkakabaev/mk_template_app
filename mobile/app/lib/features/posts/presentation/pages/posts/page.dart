import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/presentation/widgets/user_avatar.dart';
import 'package:app/features/users/users.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/routes/posts+riverpod.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_my_posts.dart';
import '../../../domain/use_cases/observe_posts_for_user.dart';
import '../../../domain/use_cases/reload_my_posts.dart';
import '../../../domain/use_cases/reload_posts_for_user.dart';
import '../../widgets/post_tile.dart';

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
    userId: widget.userId,
    observeMyPosts: getIt<ObserveMyPostsUseCase>(),
    reloadMyPosts: getIt<ReloadMyPostsUseCase>(),
    observePostsForUser: getIt<ObservePostsForUserUseCase>(),
    reloadPostsForUser: getIt<ReloadPostsForUserUseCase>(),
    observeMyUser: getIt<ObserveMyUserUseCase>(),
    observeUsers: getIt<ObserveUsersUseCase>(),
  );

  @override
  Widget buildPage(BuildContext context) {
    final blocState = bloc.state;
    final title = _PostsAppBarTitle(imageUrl: blocState.avatarUrl);
    return Scaffold(
      appBar: widget.userId == null
          ? ComparisonAppBar.bloc(title: title, onOpenRiverpod: () => getIt<PostsRiverpodRoute>().push())
          : AppBar(title: title),
      body: _buildBody(context, blocState),
    );
  }

  Widget _buildBody(BuildContext context, PostsPageBlocState blocState) {
    final ValueState(value: posts, :error) = blocState.myPosts;

    if (posts != null) {
      return _buildPosts(context, posts);
    }

    if (error != null) {
      return MyErrorWidget(error: error, onRetry: bloc.reloadMyPosts);
    }

    return const MyLoadingWidget();
  }

  Widget _buildPosts(BuildContext context, Posts posts) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: bloc.reloadMyPosts,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverList.separated(
            itemCount: posts.items.length,
            separatorBuilder: (BuildContext context, int index) => const Divider(),
            itemBuilder: (BuildContext context, int index) {
              final item = posts.items[index];
              return PostTile(post: item, onTap: () => bloc.openComments(item));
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
      mainAxisSize: MainAxisSize.min,
      children: [
        UserAvatar(imageUrl: imageUrl, radius: 16),
        const SizedBox(width: 12),
        Text(context.l10n.posts),
      ],
    );
  }
}
