import 'dart:async';

import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/routes/post_comments+riverpod.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/comment_id.dart';
import '../../../domain/entities/comments.dart';
import '../../../domain/use_cases/observe_comments_for_post.dart';
import '../../../domain/use_cases/reload_comments_for_post.dart';
import '../../../domain/use_cases/toggle_comment_like.dart';
import '../../shared/comment_tile.dart';
import '../../shared/post_comment_likes_subscription.dart';

import 'bloc.dart';

class PostCommentsPage extends StatefulWidget {
  const PostCommentsPage({super.key, required this.postId});

  final PostId postId;

  @override
  State createState() => _PostCommentsPageState();
}

class _PostCommentsPageState extends PageState<PostCommentsPage, PostCommentsPageBloc, PostCommentsPageBlocState> {
  UserId? _myUserId;

  @override
  void initState() {
    super.initState();
    disposeBag.subscriptions <<
        getIt<ObserveMyUserUseCase>()().listen((state) {
          final id = state.value?.id;
          if (!mounted || id == _myUserId) {
            return;
          }
          setState(() => _myUserId = id);
        });
  }

  Future<void> _toggleLike(CommentId commentId) async {
    final result = await getIt<ToggleCommentLikeUseCase>()(commentId);
    if (result.isError) {
      host.showError(result.requiredError);
    }
  }

  @override
  PostCommentsPageBloc createBloc() => PostCommentsPageBloc(
    host,
    postId: widget.postId,
    observeCommentsForPost: getIt<ObserveCommentsForPostUseCase>(),
    reloadCommentsForPost: getIt<ReloadCommentsForPostUseCase>(),
  );

  @override
  Widget buildPage(BuildContext context) {
    final blocState = bloc.state;
    return PostCommentLikesSubscription(
      postId: widget.postId,
      child: Scaffold(
        appBar: ComparisonAppBar.bloc(
          title: Text(context.l10n.comments),
          onOpenRiverpod: () => getIt<PostCommentsRiverpodRoute>().push(postId: widget.postId),
        ),
        body: _buildBody(context, blocState),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PostCommentsPageBlocState blocState) {
    final ValueState(value: comments, :error) = blocState.comments;

    if (comments != null) {
      return _buildComments(context, comments);
    }

    if (error != null) {
      return MyErrorWidget(error: error, onRetry: bloc.reloadComments);
    }

    return const MyLoadingWidget();
  }

  Widget _buildComments(BuildContext context, Comments comments) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: bloc.reloadComments,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (comments.items.isEmpty)
            SliverFillRemaining(child: Center(child: Text(context.l10n.noCommentsYet)))
          else
            SliverList.separated(
              itemCount: comments.items.length,
              separatorBuilder: (BuildContext context, int index) => const Divider(),
              itemBuilder: (BuildContext context, int index) {
                final item = comments.items[index];
                final mine = _myUserId;
                final canLike = mine != null && item.userId != mine;
                return CommentTile(comment: item, onLike: canLike ? () => unawaited(_toggleLike(item.id)) : null);
              },
            ),
        ],
      ),
    );
  }
}
