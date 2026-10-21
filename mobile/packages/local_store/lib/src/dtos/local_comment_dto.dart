import 'package:equatable/equatable.dart';

class LocalCommentDto extends Equatable {
  final String id;
  final String postId;
  final String userId;
  final String body;
  final String username;
  final int likesCount;
  final bool likedByMe;
  final DateTime? updatedAt;

  const LocalCommentDto({
    required this.id,
    required this.postId,
    required this.userId,
    required this.body,
    required this.username,
    this.likesCount = 0,
    this.likedByMe = false,
    this.updatedAt,
  });

  LocalCommentDto copyWith({int? likesCount, bool? likedByMe}) => LocalCommentDto(
    id: id,
    postId: postId,
    userId: userId,
    body: body,
    username: username,
    likesCount: likesCount ?? this.likesCount,
    likedByMe: likedByMe ?? this.likedByMe,
    updatedAt: updatedAt,
  );

  @override
  List<Object?> get props => [id, postId, userId, body, username, likesCount, likedByMe, updatedAt];
}
