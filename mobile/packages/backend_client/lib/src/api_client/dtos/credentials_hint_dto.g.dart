// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credentials_hint_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CredentialsHintDto _$CredentialsHintDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['username', 'password']);
  return CredentialsHintDto(
    username: json['username'] as String,
    password: json['password'] as String,
  );
}
