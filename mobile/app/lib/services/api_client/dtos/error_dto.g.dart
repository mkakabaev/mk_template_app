// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ErrorDto _$ErrorDtoFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['code', 'message']);
  return ErrorDto(
    code: json['code'] as String,
    message: json['message'] as String,
  );
}

Map<String, dynamic> _$ErrorDtoToJson(ErrorDto instance) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
};
