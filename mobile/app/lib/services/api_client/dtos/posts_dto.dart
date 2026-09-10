import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

import 'post_dto.dart';

part 'posts_dto.g.dart';

@JsonSerializable()
class PostsDto {
  const PostsDto({this.posts = const []});

  @JsonKey(name: "posts", required: true)
  final List<PostDto> posts;

  factory PostsDto.fromJson(Map<String, dynamic> json) => _$PostsDtoFromJson(json);
  Map<String, dynamic> toJson() => _$PostsDtoToJson(this);
}

FutureOr<PostsDto> deserializePostsDto(Map<String, dynamic> json) => PostsDto.fromJson(json);
