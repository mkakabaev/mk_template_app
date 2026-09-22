import 'package:app/features/posts/posts.dart';
import 'package:app/features/users/users.dart';
import 'package:equatable/equatable.dart';

import 'comment_id.dart';

class Comment extends Equatable {
  final CommentId id;
  final String body;
  final PostId postId;
  final UserId userId;
  final String username;

  const Comment({
    required this.id,
    required this.body,
    required this.postId,
    required this.userId,
    required this.username,
  });

  @override
  List<Object?> get props => [id, body, postId, userId, username];
}
