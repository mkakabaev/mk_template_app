import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';
import 'package:l10n/l10n.dart';
import 'package:posts/posts.dart';
import 'package:ui/ui.dart';
import 'package:users/users.dart';

import '../../../domain/entities/comment_id.dart';
import '../../../domain/entities/comments.dart';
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
  CommentsForPost get _notifier => ref.read(commentsForPostProvider(widget.postId).notifier);

  Future<void> _toggleLike(CommentId commentId) async {
    final result = await _notifier.toggleLike(commentId);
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

    final comments = ref.watch(provider);
    final myUserId = ref.watch(myUserIdProvider).value;

    return PostCommentLikesSubscription(
      postId: widget.postId,
      child: Scaffold(
        appBar: ComparisonAppBar.riverpod(title: Text(context.l10n.comments)),
        body: _buildBody(context, comments, myUserId),
      ),
    );
  }

  Future<void> _reload() async {
    host.hideErrors();
    await _notifier.reload();
  }

  Widget _buildBody(BuildContext context, AsyncValue<ValueState<Comments>> asyncComments, UserId? myUserId) {
    var error = asyncComments.asError?.appError;

    if (asyncComments.value case ValueState(value: final comments, error: final e)) {
      if (comments != null) {
        return _buildComments(context, comments, myUserId);
      }
      if (e != null) {
        error = e;
      }
    }

    if (error != null) {
      return ErrorPlate(error: error, onRetry: _reload);
    }

    return const LoadingPlate();
  }

  Widget _buildComments(BuildContext context, Comments comments, UserId? myUserId) {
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
                final canLike = myUserId != null && item.userId != myUserId;
                return CommentTile(comment: item, onLike: canLike ? () => unawaited(_toggleLike(item.id)) : null);
              },
            ),
        ],
      ),
    );
  }
}
