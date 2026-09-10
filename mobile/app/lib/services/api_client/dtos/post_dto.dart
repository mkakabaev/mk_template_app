import 'package:json_annotation/json_annotation.dart';

import 'misc.dart';

part 'post_dto.g.dart';

@JsonSerializable()
class PostDto {
  const PostDto({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    required this.tags,
    required this.commentsCount,
  });

  final int id;
  final String title;
  final String body;

  @JsonKey(name: "userId", fromJson: UserIdDto.fromJson, toJson: UserIdDto.toJson, required: true)
  final UserIdDto userId;

  final List<String> tags;

  @JsonKey(name: "commentsCount", defaultValue: 0)
  final int commentsCount;

  factory PostDto.fromJson(Map<String, dynamic> json) => _$PostDtoFromJson(json);
  Map<String, dynamic> toJson() => _$PostDtoToJson(this);
}
