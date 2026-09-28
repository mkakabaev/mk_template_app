import 'package:json_annotation/json_annotation.dart';

import 'misc.dart';

part 'post_dto.g.dart';

@JsonSerializable(createToJson: false)
class PostDto {
  const PostDto({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    required this.tags,
    required this.commentsCount,
    this.likesCount = 0,
    this.likedByMe = false,
    this.createdAt,
  });

  @JsonKey(fromJson: PostIdDto.fromJson, toJson: PostIdDto.toJson, required: true)
  final PostIdDto id;

  final String title;
  final String body;

  @JsonKey(name: "userId", fromJson: UserIdDto.fromJson, toJson: UserIdDto.toJson, required: true)
  final UserIdDto userId;

  final List<String> tags;

  @JsonKey(name: "commentsCount", defaultValue: 0)
  final int commentsCount;

  @JsonKey(name: "likesCount", defaultValue: 0)
  final int likesCount;

  @JsonKey(name: "likedByMe", defaultValue: false)
  final bool likedByMe;

  final DateTime? createdAt;

  factory PostDto.fromJson(Map<String, dynamic> json) => _$PostDtoFromJson(json);
}
