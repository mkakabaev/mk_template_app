import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'refresh_token_request_dto.g.dart';

@JsonSerializable(createFactory: false)
class RefreshTokenRequestDto {
  const RefreshTokenRequestDto({required this.refreshToken});

  @JsonKey(name: 'refreshToken')
  final String refreshToken;
}

FutureOr<Map<String, dynamic>> serializeRefreshTokenRequestDto(RefreshTokenRequestDto object) =>
    _$RefreshTokenRequestDtoToJson(object);
