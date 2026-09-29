// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostDto _$PostDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['id', 'userId']);
  return PostDto(
    id: PostIdDto.fromJson(json['id'] as String),
    title: json['title'] as String,
    body: json['body'] as String,
    userId: UserIdDto.fromJson(json['userId'] as String),
    tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
    commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
    likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
    likedByMe: json['likedByMe'] as bool? ?? false,
    createdAt: json['createdAt'] == null
        ? null
        : DateTime.parse(json['createdAt'] as String),
  );
}
