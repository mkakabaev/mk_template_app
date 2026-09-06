// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommentDto _$CommentDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['postId', 'userId']);
  return CommentDto(
    id: (json['id'] as num).toInt(),
    body: json['body'] as String,
    postId: (json['postId'] as num).toInt(),
    userId: UserIdDto.fromJson((json['userId'] as num).toInt()),
    username: json['username'] as String,
  );
}

Map<String, dynamic> _$CommentDtoToJson(CommentDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'body': instance.body,
      'postId': instance.postId,
      'userId': UserIdDto.toJson(instance.userId),
      'username': instance.username,
    };
