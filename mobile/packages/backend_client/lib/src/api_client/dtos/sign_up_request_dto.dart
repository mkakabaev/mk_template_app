import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'sign_up_request_dto.g.dart';

@JsonSerializable(createFactory: false)
class SignUpRequestDto {
  const SignUpRequestDto({required this.username, required this.password});

  final String username;
  final String password;
}

FutureOr<Map<String, dynamic>> serializeSignUpRequestDto(SignUpRequestDto object) => _$SignUpRequestDtoToJson(object);
