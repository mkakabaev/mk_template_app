import 'package:equatable/equatable.dart';

/// Persistence DTO for [LocalStore].
class LocalPostDto extends Equatable {
  final int id;
  final int userId;
  final String title;
  final String body;
  final List<String> tags;
  final int commentsCount;
  final DateTime? updatedAt;

  const LocalPostDto({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.tags,
    required this.commentsCount,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, userId, title, body, tags, commentsCount, updatedAt];
}
