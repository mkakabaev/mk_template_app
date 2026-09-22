import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'sign_in_response_dto.g.dart';

@JsonSerializable(createToJson: false)
class SignInResponseDto {
  const SignInResponseDto({
    required this.username,
    required this.token,
    required this.refreshToken,
    required this.userId,
  });

  @JsonKey(required: true)
  final String username;

  @JsonKey(required: true, name: 'accessToken')
  final String token;

  @JsonKey(required: true, name: 'refreshToken')
  final String refreshToken;

  @JsonKey(required: true, name: 'id')
  final String userId;

  factory SignInResponseDto.fromJson(Map<String, dynamic> json) => _$SignInResponseDtoFromJson(json);
}

FutureOr<SignInResponseDto> deserializeSignInResponseDto(Map<String, dynamic> json) => SignInResponseDto.fromJson(json);
