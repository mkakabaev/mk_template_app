import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'refresh_token_request_dto.g.dart';

@JsonSerializable()
class RefreshTokenRequestDto {
  const RefreshTokenRequestDto({required this.refreshToken});

  @JsonKey(name: 'refreshToken')
  final String refreshToken;

  factory RefreshTokenRequestDto.fromJson(Map<String, dynamic> json) => _$RefreshTokenRequestDtoFromJson(json);
  Map<String, dynamic> toJson() => _$RefreshTokenRequestDtoToJson(this);
}

FutureOr<Map<String, dynamic>> serializeRefreshTokenRequestDto(RefreshTokenRequestDto object) => object.toJson();
