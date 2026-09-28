import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/comment_id.dart';
import '../../../domain/entities/comments.dart';
import '../../../domain/use_cases/toggle_comment_like.dart';
import '../../shared/comment_tile.dart';
import '../../shared/post_comment_likes_subscription.dart';

import 'provider.dart';

class PostCommentsPageRiverpod extends RiverpodPage {
  final PostId postId;

  const PostCommentsPageRiverpod({super.key, super.host, required this.postId});

  @override
  RiverpodPageState<PostCommentsPageRiverpod> createState() => _PostCommentsPageRiverpodState();
}

class _PostCommentsPageRiverpodState extends RiverpodPageState<PostCommentsPageRiverpod> {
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
  Widget buildPage(BuildContext context) {
    final provider = commentsForPostProvider(widget.postId);
    ref.listen(provider, (_, next) {
      if (next case AsyncData(value: ValueStateLoadFailed(:final error, value: final comments)) when comments != null) {
        host.showError(error);
      }
    });

    final asyncComments = ref.watch(provider);
    return PostCommentLikesSubscription(
      postId: widget.postId,
      child: Scaffold(
        appBar: ComparisonAppBar.riverpod(title: Text(context.l10n.comments)),
        body: _buildBody(context, asyncComments),
      ),
    );
  }

  Future<void> _reload() async {
    host.hideErrors();
    await ref.read(commentsForPostProvider(widget.postId).notifier).reload();
  }

  Widget _buildBody(BuildContext context, AsyncValue<ValueState<Comments>> asyncComments) {
    var error = asyncComments.asError?.myError;

    if (asyncComments.value case ValueState(value: final comments, error: final e)) {
      if (comments != null) {
        return _buildComments(context, comments);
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

  Widget _buildComments(BuildContext context, Comments comments) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: _reload,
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
