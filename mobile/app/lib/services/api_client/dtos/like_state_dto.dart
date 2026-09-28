import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'like_state_dto.g.dart';

@JsonSerializable(createToJson: false)
class LikeStateDto {
  const LikeStateDto({required this.likesCount, required this.likedByMe});

  @JsonKey(name: 'likesCount')
  final int likesCount;

  @JsonKey(name: 'likedByMe')
  final bool likedByMe;
}

FutureOr<LikeStateDto> deserializeLikeStateDto(Map<String, dynamic> json) => _$LikeStateDtoFromJson(json);
