import 'package:equatable/equatable.dart';

/// Persistence DTO for [LocalStore].
class LocalPostDto extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String body;
  final List<String> tags;
  final int commentsCount;
  final int likesCount;
  final bool likedByMe;
  final DateTime? updatedAt;

  const LocalPostDto({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.tags,
    required this.commentsCount,
    this.likesCount = 0,
    this.likedByMe = false,
    this.updatedAt,
  });

  LocalPostDto copyWith({int? likesCount, bool? likedByMe}) => LocalPostDto(
    id: id,
    userId: userId,
    title: title,
    body: body,
    tags: tags,
    commentsCount: commentsCount,
    likesCount: likesCount ?? this.likesCount,
    likedByMe: likedByMe ?? this.likedByMe,
    updatedAt: updatedAt,
  );

  @override
  List<Object?> get props => [id, userId, title, body, tags, commentsCount, likesCount, likedByMe, updatedAt];
}
