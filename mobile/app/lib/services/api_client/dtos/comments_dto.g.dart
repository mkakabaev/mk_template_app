// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comments_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommentsDto _$CommentsDtoFromJson(Map<String, dynamic> json) => CommentsDto(
  comments:
      (json['comments'] as List<dynamic>?)
          ?.map((e) => CommentDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$CommentsDtoToJson(CommentsDto instance) =>
    <String, dynamic>{'comments': instance.comments};
