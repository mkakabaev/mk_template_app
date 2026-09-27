import 'package:app/features/users/users.dart';
import 'package:equatable/equatable.dart';

import 'post_id.dart';

class Post extends Equatable {
  final PostId id;
  final String title;
  final UserId userId;
  final String body;
  final List<String> tags;
  final int commentsCount;
  final DateTime? createdAt;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.tags,
    required this.commentsCount,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, title, body, tags, commentsCount, createdAt];
}
