// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'like_subscription_message_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$LikeSubscriptionMessageDtoToJson(
  LikeSubscriptionMessageDto instance,
) => <String, dynamic>{
  'type': _$LikeSocketMessageTypeEnumMap[instance.type]!,
  'scope': _$LikeSocketScopeEnumMap[instance.scope]!,
  'userIds': ?instance.userIds,
  'postIds': ?instance.postIds,
};

const _$LikeSocketMessageTypeEnumMap = {
  LikeSocketMessageType.subscribe: 'likes.subscribe',
  LikeSocketMessageType.unsubscribe: 'likes.unsubscribe',
  LikeSocketMessageType.updated: 'likes.updated',
};

const _$LikeSocketScopeEnumMap = {
  LikeSocketScope.userPosts: 'userPosts',
  LikeSocketScope.postComments: 'postComments',
};
