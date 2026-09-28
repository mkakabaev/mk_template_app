import 'package:equatable/equatable.dart';

import 'package:app/features/posts/posts.dart';
import 'package:app/features/users/users.dart';

import 'comment_id.dart';

class Comment extends Equatable {
  final CommentId id;
  final String body;
  final PostId postId;
  final UserId userId;
  final String username;
  final int likesCount;
  final bool likedByMe;

  const Comment({
    required this.id,
    required this.body,
    required this.postId,
    required this.userId,
    required this.username,
    this.likesCount = 0,
    this.likedByMe = false,
  });

  @override
  List<Object?> get props => [id, body, postId, userId, username, likesCount, likedByMe];
}
