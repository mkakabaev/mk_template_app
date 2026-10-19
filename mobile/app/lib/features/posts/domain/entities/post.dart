import 'package:equatable/equatable.dart';

import 'package:app/features/users/users.dart';

import 'post_id.dart';

class Post extends Equatable {
  final PostId id;
  final String title;
  final UserId userId;
  final String body;
  final List<String> tags;
  final int commentsCount;
  final int likesCount;
  final bool likedByMe;
  final DateTime? createdAt;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.tags,
    required this.commentsCount,
    this.likesCount = 0,
    this.likedByMe = false,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, title, body, tags, commentsCount, likesCount, likedByMe, createdAt];
}
