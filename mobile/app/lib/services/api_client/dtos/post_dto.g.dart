// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostDto _$PostDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['userId']);
  return PostDto(
    id: (json['id'] as num).toInt(),
    title: json['title'] as String,
    body: json['body'] as String,
    userId: UserIdDto.fromJson((json['userId'] as num).toInt()),
    tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
    commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
  );
}

Map<String, dynamic> _$PostDtoToJson(PostDto instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'body': instance.body,
  'userId': UserIdDto.toJson(instance.userId),
  'tags': instance.tags,
  'commentsCount': instance.commentsCount,
};
