import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'credentials_hint_dto.g.dart';

@JsonSerializable(createToJson: false)
class CredentialsHintDto {
  const CredentialsHintDto({required this.username, required this.password});

  @JsonKey(required: true)
  final String username;

  @JsonKey(required: true)
  final String password;

  factory CredentialsHintDto.fromJson(Map<String, dynamic> json) => _$CredentialsHintDtoFromJson(json);
}

FutureOr<CredentialsHintDto> deserializeCredentialsHintDto(Map<String, dynamic> json) =>
    CredentialsHintDto.fromJson(json);
