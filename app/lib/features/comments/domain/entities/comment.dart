import 'package:app/features/users/users.dart';
import 'package:equatable/equatable.dart';

class Comment extends Equatable {
  final int id;
  final String body;
  final int postId;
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
