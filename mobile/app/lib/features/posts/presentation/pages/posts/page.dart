import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/routes/posts+riverpod.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/posts.dart';
import '../../../domain/use_cases/observe_my_posts.dart';
import '../../../domain/use_cases/reload_my_posts.dart';

import 'bloc.dart';

class PostsPage extends StatefulWidget {
  const PostsPage({super.key});

  @override
  State createState() => _PostsPageState();
}

class _PostsPageState extends PageState<PostsPage, PostsPageBloc, PostsPageBlocState> {
  @override
  PostsPageBloc createBloc() =>
      PostsPageBloc(host, observeMyPosts: getIt<ObserveMyPostsUseCase>(), reloadMyPosts: getIt<ReloadMyPostsUseCase>());

  @override
  Widget buildPage(BuildContext context) {
    final blocState = bloc.state;
    return Scaffold(
      appBar: ComparisonAppBar.bloc(
        title: Text(context.l10n.posts),
        onOpenRiverpod: () => getIt<PostsRiverpodRoute>().push(),
      ),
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
              return ListTile(
                title: Text(item.title),
                subtitle: Text(item.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Text(context.l10n.commentsCount(item.commentsCount)),
                onTap: () => bloc.openComments(item),
              );
            },
          ),
        ],
      ),
    );
  }
}
