import 'package:core/core.dart';

import 'package:app/services/api_client/api_client.dart';
import 'package:app/services/realtime/dtos/like_updated_message_dto.dart';
import 'package:app/services/realtime/realtime_client.dart';

import '../test_app_config.dart';

/// [RealtimeClient] whose like stream is fed by tests. It does not open a socket.
class FakeRealtimeClient extends RealtimeClient {
  FakeRealtimeClient(ApiClient api) : super(testAppConfig, api);

  final events = PublishSubject<LikeEventDto>();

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
