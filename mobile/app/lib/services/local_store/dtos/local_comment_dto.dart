import 'package:equatable/equatable.dart';

class LocalCommentDto extends Equatable {
  final String id;
  final String postId;
  final String userId;
  final String body;
  final String username;
  final DateTime? updatedAt;

  const LocalCommentDto({
    required this.id,
    required this.postId,
    required this.userId,
    required this.body,
    required this.username,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, postId, userId, body, username, updatedAt];
}
