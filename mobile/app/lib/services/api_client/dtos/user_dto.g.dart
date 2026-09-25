// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDto _$UserDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['username', 'id']);
  return UserDto(
    username: json['username'] as String,
    firstName: json['firstName'] as String? ?? '',
    lastName: json['lastName'] as String? ?? '',
    id: UserIdDto.fromJson(json['id'] as String),
    imageUrl: json['image'] as String?,
  );
}
