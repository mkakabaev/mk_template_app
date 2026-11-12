import 'package:json_annotation/json_annotation.dart';

part 'error_dto.g.dart';

@JsonSerializable(createToJson: false)
class ErrorDto {
  const new({required this.code, required this.message});

  @JsonKey(required: true)
  final String code;

  @JsonKey(required: true)
  final String message;

  factory fromJson(Map<String, dynamic> json) => _$ErrorDtoFromJson(json);
}
