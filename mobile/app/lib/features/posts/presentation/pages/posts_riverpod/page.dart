import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app/di/di.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/navigation/routes/post_comments+riverpod.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/post.dart';
import '../../../domain/entities/posts.dart';

import 'provider.dart';

class PostsPageRiverpod extends RiverpodPage {
  const PostsPageRiverpod({super.key, super.host});

  @override
  RiverpodPageState<PostsPageRiverpod> createState() => _PostsPageRiverpodState();
}

class _PostsPageRiverpodState extends RiverpodPageState<PostsPageRiverpod> {
  @override
  void initState() {
    super.initState();

    Future(() {
      if (!mounted) {
        return;
      }
      final current = ref.read(myPostsProvider).value;
      if (current == null || current.isEmpty || current.error != null) {
        unawaited(_reload());
      }
    });
  }

  @override
  Widget buildPage(BuildContext context) {
    ref.listen(myPostsProvider, (_, next) {
      if (next case AsyncData(value: ValueStateLoadFailed(:final error, value: final posts)) when posts != null) {
        host.showError(error);
      }
    });

    final asyncPosts = ref.watch(myPostsProvider);
    return Scaffold(
      appBar: ComparisonAppBar.riverpod(title: Text(context.l10n.posts)),
      body: _buildBody(context, asyncPosts),
    );
  }

  Future<void> _reload() async {
    host.hideErrors();
    await ref.read(myPostsProvider.notifier).reload();
  }

  void _openComments(Post post) {
    getIt<PostCommentsRiverpodRoute>().push(postId: post.id);
  }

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

  Widget _buildPosts(BuildContext context, Posts posts) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: _reload,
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
                onTap: () => _openComments(item),
              );
            },
          ),
        ],
      ),
    );
  }
}
