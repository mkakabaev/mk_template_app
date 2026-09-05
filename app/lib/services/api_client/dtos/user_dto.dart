import 'dart:async';

import 'package:json_annotation/json_annotation.dart';

import 'misc.dart';

part 'user_dto.g.dart';

@JsonSerializable()
class UserDto {
  const UserDto({
    required this.username,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.id,
    this.imageUrl,
  });

  @JsonKey(required: true)
  final String password;

  @JsonKey(required: true)
  final String username;

  @JsonKey(defaultValue: '')
  final String lastName;

  @JsonKey(defaultValue: '')
  final String firstName;

  @JsonKey(name: 'image')
  final String? imageUrl;

  @JsonKey(required: true, name: "id", fromJson: UserIdDto.fromJson, toJson: UserIdDto.toJson)
  final UserIdDto id;

  factory UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);
  Map<String, dynamic> toJson() => _$UserDtoToJson(this);
}

FutureOr<UserDto> deserializeUserDto(Map<String, dynamic> json) => UserDto.fromJson(json);
