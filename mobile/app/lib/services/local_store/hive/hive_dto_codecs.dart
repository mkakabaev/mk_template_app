import 'package:app/services/local_store/local_store.dart';

extension LocalUserDtoHive on LocalUserDto {
  Map<String, Object?> toHiveMap() => {
    'id': id,
    'username': username,
    'firstName': firstName,
    'lastName': lastName,
    'imageUrl': imageUrl,
    'updatedAt': updatedAt?.toIso8601String(),
  };

  static LocalUserDto fromHiveMap(Map<dynamic, dynamic> map) => LocalUserDto(
    id: map['id'] as String,
    username: map['username'] as String,
    firstName: map['firstName'] as String,
    lastName: map['lastName'] as String,
    imageUrl: map['imageUrl'] as String?,
    updatedAt: _parseDate(map['updatedAt']),
  );
}

extension LocalPostDtoHive on LocalPostDto {
  Map<String, Object?> toHiveMap() => {
    'id': id,
    'userId': userId,
    'title': title,
    'body': body,
    'tags': tags,
    'commentsCount': commentsCount,
    'likesCount': likesCount,
    'likedByMe': likedByMe,
    'updatedAt': updatedAt?.toIso8601String(),
  };

  static LocalPostDto fromHiveMap(Map<dynamic, dynamic> map) => LocalPostDto(
    id: map['id'] as String,
    userId: map['userId'] as String,
    title: map['title'] as String,
    body: map['body'] as String,
    tags: (map['tags'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
    commentsCount: map['commentsCount'] as int? ?? 0,
    likesCount: map['likesCount'] as int? ?? 0,
    likedByMe: map['likedByMe'] as bool? ?? false,
    updatedAt: _parseDate(map['updatedAt']),
  );
}

extension LocalCommentDtoHive on LocalCommentDto {
  Map<String, Object?> toHiveMap() => {
    'id': id,
    'postId': postId,
    'userId': userId,
    'body': body,
    'username': username,
    'likesCount': likesCount,
    'likedByMe': likedByMe,
    'updatedAt': updatedAt?.toIso8601String(),
  };

  static LocalCommentDto fromHiveMap(Map<dynamic, dynamic> map) => LocalCommentDto(
    id: map['id'] as String,
    postId: map['postId'] as String,
    userId: map['userId'] as String,
    body: map['body'] as String,
    username: map['username'] as String,
    likesCount: map['likesCount'] as int? ?? 0,
    likedByMe: map['likedByMe'] as bool? ?? false,
    updatedAt: _parseDate(map['updatedAt']),
  );
}

DateTime? _parseDate(Object? raw) {
  if (raw is! String || raw.isEmpty) {
    return null;
  }
  return DateTime.tryParse(raw);
}
