// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_in_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignInResponseDto _$SignInResponseDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['username', 'accessToken', 'refreshToken', 'id'],
  );
  return SignInResponseDto(
    username: json['username'] as String,
    token: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    userId: (json['id'] as num).toInt(),
  );
}
