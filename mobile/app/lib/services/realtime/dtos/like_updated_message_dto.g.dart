// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'like_updated_message_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LikeUpdatedMessageDto _$LikeUpdatedMessageDtoFromJson(
  Map<String, dynamic> json,
) => LikeUpdatedMessageDto(
  type: $enumDecode(_$LikeSocketMessageTypeEnumMap, json['type']),
  items: (json['items'] as List<dynamic>)
      .map((e) => LikeEventDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

const _$LikeSocketMessageTypeEnumMap = {
  LikeSocketMessageType.subscribe: 'likes.subscribe',
  LikeSocketMessageType.unsubscribe: 'likes.unsubscribe',
  LikeSocketMessageType.updated: 'likes.updated',
};

LikeEventDto _$LikeEventDtoFromJson(Map<String, dynamic> json) => LikeEventDto(
  targetType: $enumDecode(_$LikeEventTargetTypeEnumMap, json['targetType']),
  targetId: json['targetId'] as String,
  likesCount: (json['likesCount'] as num).toInt(),
  likedByMe: json['likedByMe'] as bool,
);

const _$LikeEventTargetTypeEnumMap = {
  LikeEventTargetType.post: 'post',
  LikeEventTargetType.comment: 'comment',
};
