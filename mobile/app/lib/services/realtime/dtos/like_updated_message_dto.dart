import 'package:json_annotation/json_annotation.dart';

import 'like_subscription_message_dto.dart';

part 'like_updated_message_dto.g.dart';

@JsonEnum(valueField: 'wire')
enum LikeEventTargetType {
  post('post'),
  comment('comment');

  const LikeEventTargetType(this.wire);

  final String wire;
}

@JsonSerializable(createToJson: false)
class LikeUpdatedMessageDto {
  const LikeUpdatedMessageDto({required this.type, required this.items});

  final LikeSocketMessageType type;
  final List<LikeEventDto> items;

  factory LikeUpdatedMessageDto.fromJson(Map<String, dynamic> json) => _$LikeUpdatedMessageDtoFromJson(json);
}

@JsonSerializable(createToJson: false)
class LikeEventDto {
  const LikeEventDto({
    required this.targetType,
    required this.targetId,
    required this.likesCount,
    required this.likedByMe,
  });

  final LikeEventTargetType targetType;
  final String targetId;
  final int likesCount;
  final bool likedByMe;

  factory LikeEventDto.fromJson(Map<String, dynamic> json) => _$LikeEventDtoFromJson(json);
}
