import 'package:flutter/foundation.dart';

import 'dtos/like_updated_message_dto.dart';

export 'dtos/like_updated_message_dto.dart';

abstract class RealtimeClient {
  Stream<LikeEventDto> get likeChanges;

  RealtimeClient();

  void subscribeUserPosts(String userId);

  void unsubscribeUserPosts(String userId);

  void subscribePostComments(String postId);

  void unsubscribePostComments(String postId);

  @visibleForTesting
  Future<void> dispose() async {}
}
