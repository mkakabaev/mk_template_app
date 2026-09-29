import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

import 'comment_dto.dart';

part 'comments_dto.g.dart';

@JsonSerializable(createToJson: false)
class CommentsDto {
  const CommentsDto({this.comments = const []});

  final List<CommentDto> comments;
}

FutureOr<CommentsDto> deserializeCommentsDto(Map<String, dynamic> json) => _$CommentsDtoFromJson(json);
