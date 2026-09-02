import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

import 'package:app/features/posts/posts.dart';

import 'post_dto.dart';

part 'posts_dto.g.dart';

@JsonSerializable()
class PostsDto {
  const PostsDto({this.posts = const []});

  final List<PostDto> posts;

  factory PostsDto.fromJson(Map<String, dynamic> json) => _$PostsDtoFromJson(json);
  Map<String, dynamic> toJson() => _$PostsDtoToJson(this);
}

FutureOr<PostsDto> deserializePostsDto(Map<String, dynamic> json) => PostsDto.fromJson(json);

extension PostsDtoMapper on PostsDto {
  Posts toPosts() => Posts(items: posts.map((e) => e.toPost()).toList());
}
