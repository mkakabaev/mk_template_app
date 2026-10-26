import 'package:posts/posts.dart';

/// Jumps from the BLoC comments page to the riverpod comparison page.
///
/// Same app destination as [OpenPostCommentsRiverpod] (`CommentsRiverpodRoute`);
/// two ports / one route is intentional — callers keep distinct port types.
abstract interface class SwitchToCommentsRiverpod {
  void push({required PostId postId});
}
