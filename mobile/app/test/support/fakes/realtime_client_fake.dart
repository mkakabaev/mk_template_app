import 'package:core/core.dart';

import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/backend_client/realtime/realtime_client.dart';

/// [RealtimeClient] whose like stream is fed by tests. It does not open a socket.
class FakeRealtimeClient extends RealtimeClient {
  final events = PublishSubject<LikeEventDto>();

  FakeRealtimeClient(ApiClient _);

  @override
  Stream<LikeEventDto> get likeChanges => events.stream;

  @override
  void subscribeUserPosts(String userId) {}

  @override
  void unsubscribeUserPosts(String userId) {}

  @override
  void subscribePostComments(String postId) {}

  @override
  void unsubscribePostComments(String postId) {}

  @override
  Future<void> dispose() async {
    await events.close();
    await super.dispose();
  }
}
