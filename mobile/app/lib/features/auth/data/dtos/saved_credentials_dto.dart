import 'package:json_annotation/json_annotation.dart';

part 'saved_credentials_dto.g.dart';

@JsonSerializable()
class SavedCredentialsDto {
  const SavedCredentialsDto({required this.userId, required this.token, this.refreshToken = ''});

  final String userId;

  @JsonKey(required: true)
  final String token;

  @JsonKey(defaultValue: '')
  final String refreshToken;

  factory SavedCredentialsDto.fromJson(Map<String, dynamic> json) => _$SavedCredentialsDtoFromJson(json);
  Map<String, dynamic> toJson() => _$SavedCredentialsDtoToJson(this);
}
