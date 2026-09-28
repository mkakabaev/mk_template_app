// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommentDto _$CommentDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id', 'postId', 'userId']);
  return CommentDto(
    id: CommentIdDto.fromJson(json['id'] as String),
    body: json['body'] as String,
    postId: PostIdDto.fromJson(json['postId'] as String),
    userId: UserIdDto.fromJson(json['userId'] as String),
    username: json['username'] as String,
    likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
    likedByMe: json['likedByMe'] as bool? ?? false,
  );
}
