import 'package:flutter/widgets.dart';

import 'package:app/di/di.dart';
import 'package:app/features/posts/posts.dart';

import '../../domain/use_cases/subscribe_to_post_comment_likes.dart';
import '../../domain/use_cases/unsubscribe_from_post_comment_likes.dart';

/// Registers like counts for one post's comments while [child] is mounted.
class PostCommentLikesSubscription extends StatefulWidget {
  final PostId postId;
  final Widget child;

  const PostCommentLikesSubscription({super.key, required this.postId, required this.child});

  @override
  State<PostCommentLikesSubscription> createState() => _PostCommentLikesSubscriptionState();
}

class _PostCommentLikesSubscriptionState extends State<PostCommentLikesSubscription> {
  @override
  void initState() {
    super.initState();
    getIt<SubscribeToPostCommentLikesUseCase>()(widget.postId);
  }

  @override
  void didUpdateWidget(covariant PostCommentLikesSubscription oldWidget) {
    super.didUpdateWidget(oldWidget);
    assert(oldWidget.postId == widget.postId, 'PostCommentLikesSubscription.postId must stay stable');
  }

  @override
  void dispose() {
    getIt<UnsubscribeFromPostCommentLikesUseCase>()(widget.postId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
