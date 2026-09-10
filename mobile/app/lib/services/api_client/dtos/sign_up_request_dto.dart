import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'sign_up_request_dto.g.dart';

@JsonSerializable()
class SignUpRequestDto {
  const SignUpRequestDto({required this.username, required this.password});

  final String username;
  final String password;

  factory SignUpRequestDto.fromJson(Map<String, dynamic> json) => _$SignUpRequestDtoFromJson(json);
  Map<String, dynamic> toJson() => _$SignUpRequestDtoToJson(this);
}

FutureOr<Map<String, dynamic>> serializeSignUpRequestDto(SignUpRequestDto object) => object.toJson();
