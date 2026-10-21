import 'package:json_annotation/json_annotation.dart';

part 'like_subscription_message_dto.g.dart';

@JsonEnum(valueField: 'wire')
enum LikeSocketMessageType {
  subscribe('likes.subscribe'),
  unsubscribe('likes.unsubscribe'),
  updated('likes.updated');

  const LikeSocketMessageType(this.wire);

  final String wire;
}

@JsonEnum(valueField: 'wire')
enum LikeSocketScope {
  userPosts('userPosts'),
  postComments('postComments');

  const LikeSocketScope(this.wire);

  final String wire;
}

@JsonSerializable(createFactory: false, includeIfNull: false)
class LikeSubscriptionMessageDto {
  const LikeSubscriptionMessageDto({required this.type, required this.scope, this.userIds, this.postIds});

  final LikeSocketMessageType type;
  final LikeSocketScope scope;
  final List<String>? userIds;
  final List<String>? postIds;

  Map<String, dynamic> toJson() => _$LikeSubscriptionMessageDtoToJson(this);
}
