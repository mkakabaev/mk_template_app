import 'package:json_annotation/json_annotation.dart';

part 'like_socket_auth_message_dto.g.dart';

@JsonSerializable(createFactory: false, includeIfNull: false)
class LikeSocketAuthMessageDto {
  const LikeSocketAuthMessageDto({required this.authorization, this.deviceTag}) : type = 'auth';

  final String type;
  final String authorization;
  final String? deviceTag;

  factory LikeSocketAuthMessageDto.bearer(String token, {String? deviceTag}) {
    final tag = deviceTag;
    return LikeSocketAuthMessageDto(
      authorization: 'Bearer $token',
      deviceTag: (tag != null && tag.isNotEmpty) ? tag : null,
    );
  }

  Map<String, dynamic> toJson() => _$LikeSocketAuthMessageDtoToJson(this);
}
