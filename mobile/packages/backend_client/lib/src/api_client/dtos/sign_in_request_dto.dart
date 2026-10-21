import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

part 'sign_in_request_dto.g.dart';

@JsonSerializable(createFactory: false)
class SignInRequestDto {
  const SignInRequestDto({required this.username, required this.password});

  final String username;
  final String password;
}

FutureOr<Map<String, dynamic>> serializeSignInRequestDto(SignInRequestDto object) => _$SignInRequestDtoToJson(object);
