import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

import 'user_dto.dart';
part 'users_dto.g.dart';

@JsonSerializable(createToJson: false)
class UsersDto {
  const UsersDto({this.users = const []});

  final List<UserDto> users;
}

FutureOr<UsersDto> deserializeUsersDto(Map<String, dynamic> json) => _$UsersDtoFromJson(json);
