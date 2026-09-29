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

  @JsonKey(fromJson: CommentIdDto.fromJson, toJson: CommentIdDto.toJson, required: true)
  final CommentIdDto id;

  final String body;

  @JsonKey(name: "postId", fromJson: PostIdDto.fromJson, toJson: PostIdDto.toJson, required: true)
  final PostIdDto postId;

  @JsonKey(name: "userId", fromJson: UserIdDto.fromJson, toJson: UserIdDto.toJson, required: true)
  final UserIdDto userId;

  final String username;

  @JsonKey(name: "likesCount", defaultValue: 0)
  final int likesCount;

  @JsonKey(name: "likedByMe", defaultValue: false)
  final bool likedByMe;

  factory CommentDto.fromJson(Map<String, dynamic> json) => _$CommentDtoFromJson(json);
}
