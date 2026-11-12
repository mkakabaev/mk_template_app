import 'dtos/like_updated_message_dto.dart';

export 'dtos/like_updated_message_dto.dart';

abstract class RealtimeClient() {
  Stream<LikeEventDto> get likeChanges;

  void subscribeUserPosts(String userId);

  void unsubscribeUserPosts(String userId);

  void subscribePostComments(String postId);

  void unsubscribePostComments(String postId);
}
