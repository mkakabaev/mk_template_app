import 'package:json_annotation/json_annotation.dart';

part 'like_subscription_message_dto.g.dart';

@JsonEnum(valueField: 'wire')
enum LikeSocketMessageType(final String wire) {
  subscribe('likes.subscribe'),
  unsubscribe('likes.unsubscribe'),
  updated('likes.updated'),
}

@JsonEnum(valueField: 'wire')
enum LikeSocketScope(final String wire) {
  userPosts('userPosts'),
  postComments('postComments'),
}

@JsonSerializable(createFactory: false, includeIfNull: false)
class LikeSubscriptionMessageDto {
  const new({required this.type, required this.scope, this.userIds, this.postIds});

  final LikeSocketMessageType type;
  final LikeSocketScope scope;
  final List<String>? userIds;
  final List<String>? postIds;

  Map<String, dynamic> toJson() => _$LikeSubscriptionMessageDtoToJson(this);
}
