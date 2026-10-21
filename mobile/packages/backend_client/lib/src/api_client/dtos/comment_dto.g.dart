// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommentDto _$CommentDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id', 'postId', 'userId']);
  return CommentDto(
    id: json['id'] as CommentIdDto,
    body: json['body'] as String,
    postId: json['postId'] as PostIdDto,
    userId: json['userId'] as UserIdDto,
    username: json['username'] as String,
    likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
    likedByMe: json['likedByMe'] as bool? ?? false,
  );
}
