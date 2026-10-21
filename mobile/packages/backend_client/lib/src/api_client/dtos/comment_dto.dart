import 'package:json_annotation/json_annotation.dart';

import 'misc.dart';

part 'comment_dto.g.dart';

@JsonSerializable(createToJson: false)
class CommentDto {
  const CommentDto({
    required this.id,
    required this.body,
    required this.postId,
    required this.userId,
    required this.username,
    this.likesCount = 0,
    this.likedByMe = false,
  });

  @JsonKey(required: true)
  final CommentIdDto id;

  final String body;

  @JsonKey(name: "postId", required: true)
  final PostIdDto postId;

  @JsonKey(name: "userId", required: true)
  final UserIdDto userId;

  final String username;

  @JsonKey(name: "likesCount", defaultValue: 0)
  final int likesCount;

  @JsonKey(name: "likedByMe", defaultValue: false)
  final bool likedByMe;

  factory CommentDto.fromJson(Map<String, dynamic> json) => _$CommentDtoFromJson(json);
}
