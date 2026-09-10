import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

import 'comment_dto.dart';

part 'comments_dto.g.dart';

@JsonSerializable()
class CommentsDto {
  const CommentsDto({this.comments = const []});

  final List<CommentDto> comments;

  factory CommentsDto.fromJson(Map<String, dynamic> json) => _$CommentsDtoFromJson(json);
  Map<String, dynamic> toJson() => _$CommentsDtoToJson(this);
}

FutureOr<CommentsDto> deserializeCommentsDto(Map<String, dynamic> json) => CommentsDto.fromJson(json);
