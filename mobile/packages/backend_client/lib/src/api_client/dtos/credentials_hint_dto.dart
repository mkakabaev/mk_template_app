import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'credentials_hint_dto.g.dart';

@JsonSerializable(createToJson: false)
class CredentialsHintDto {
  const new({required this.username, required this.password});

  @JsonKey(required: true)
  final String username;

  @JsonKey(required: true)
  final String password;
}

FutureOr<CredentialsHintDto> deserializeCredentialsHintDto(Map<String, dynamic> json) =>
    _$CredentialsHintDtoFromJson(json);
