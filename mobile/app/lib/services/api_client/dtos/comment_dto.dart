import 'package:json_annotation/json_annotation.dart';

import 'misc.dart';

part 'comment_dto.g.dart';

@JsonSerializable()
class CommentDto {
  const CommentDto({
    required this.id,
    required this.body,
    required this.postId,
    required this.userId,
    required this.username,
  });

  @JsonKey(fromJson: CommentIdDto.fromJson, toJson: CommentIdDto.toJson, required: true)
  final CommentIdDto id;

  final String body;

  @JsonKey(name: "postId", fromJson: PostIdDto.fromJson, toJson: PostIdDto.toJson, required: true)
  final PostIdDto postId;

  @JsonKey(name: "userId", fromJson: UserIdDto.fromJson, toJson: UserIdDto.toJson, required: true)
  final UserIdDto userId;

  final String username;

  factory CommentDto.fromJson(Map<String, dynamic> json) => _$CommentDtoFromJson(json);
  Map<String, dynamic> toJson() => _$CommentDtoToJson(this);
}
