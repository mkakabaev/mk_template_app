import 'package:json_annotation/json_annotation.dart';

part 'error_dto.g.dart';

@JsonSerializable(createToJson: false)
class ErrorDto {
  const ErrorDto({required this.code, required this.message});

  @JsonKey(required: true)
  final String code;

  @JsonKey(required: true)
  final String message;

  factory ErrorDto.fromJson(Map<String, dynamic> json) => _$ErrorDtoFromJson(json);
}
