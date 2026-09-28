import 'package:flutter/widgets.dart';

import 'package:app/di/di.dart';
import 'package:app/features/users/users.dart';

import '../../domain/use_cases/subscribe_to_user_post_likes.dart';
import '../../domain/use_cases/unsubscribe_from_user_post_likes.dart';

/// Registers like counts for one user's posts while [child] is mounted.
class UserPostLikesSubscription extends StatefulWidget {
  final UserId userId;
  final Widget child;

  const UserPostLikesSubscription({super.key, required this.userId, required this.child});

  @override
  State<UserPostLikesSubscription> createState() => _UserPostLikesSubscriptionState();
}

class _UserPostLikesSubscriptionState extends State<UserPostLikesSubscription> {
  @override
  void initState() {
    super.initState();
    getIt<SubscribeToUserPostLikesUseCase>()(widget.userId);
  }

  @override
  void didUpdateWidget(covariant UserPostLikesSubscription oldWidget) {
    super.didUpdateWidget(oldWidget);
    assert(oldWidget.userId == widget.userId, 'UserPostLikesSubscription.userId must stay stable');
  }

  @override
  void dispose() {
    getIt<UnsubscribeFromUserPostLikesUseCase>()(widget.userId);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
