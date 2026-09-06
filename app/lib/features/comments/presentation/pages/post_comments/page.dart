import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';

import 'package:app/features/posts/posts.dart';
import 'package:app/ui/ui.dart';

import '../../../domain/entities/comments.dart';

import 'bloc.dart';

class PostCommentsPage extends StatefulWidget {
  const PostCommentsPage({super.key, required this.postId, this.post});

  final int postId;
  final Post? post;

  @override
  State createState() => _PostCommentsPageState();
}

class _PostCommentsPageState extends PageState<PostCommentsPage, PostCommentsPageBloc, PostCommentsPageBlocState> {
  @override
  PostCommentsPageBloc createBloc() => PostCommentsPageBloc(host, postId: widget.postId);

  @override
  Widget buildPage(BuildContext context, PostCommentsPageBlocState blocState) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.post?.title ?? 'Comments')),
      body: _buildBody(context, blocState),
    );
  }

  Widget _buildBody(BuildContext context, PostCommentsPageBlocState blocState) {
    final ValueState(value: comments, :error) = blocState.comments;

    if (comments != null) {
      return _buildComments(context, comments);
    }

    if (error != null) {
      return MyErrorWidget(error: error, onRetry: () => unawaited(bloc.reloadComments()));
    }

    return const MyLoadingWidget();
  }

  Widget _buildComments(BuildContext _, Comments comments) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: bloc.reloadComments,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (comments.items.isEmpty)
            const SliverFillRemaining(
              child: Center(child: Text('No comments yet')),
            )
          else
            SliverList.separated(
              separatorBuilder: (BuildContext context, int index) => const Divider(),
              itemBuilder: (BuildContext context, int index) {
                if (index >= comments.items.length) {
                  return null;
                }
                final item = comments.items[index];
                return ListTile(title: Text(item.username), subtitle: Text(item.body));
              },
            ),
        ],
      ),
    );
  }
}
