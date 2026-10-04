import 'package:app/app_config.dart';
import 'package:app/di/di.dart';

import '../backend_client_config.dart';
import '../backend_session.dart';
import '../client_device_tag.dart';

import 'graphql/graphql_realtime_client.dart';
import 'realtime_client.dart';
import 'web_socket/websocket_realtime_client.dart';

@module
abstract class RealtimeClientModule {
  @lazySingleton
  RealtimeClient realtimeClient(AppConfig config, BackendSession session, ClientDeviceTag deviceTag) {
    final backendClient = config.backendClient;
    return switch (backendClient) {
      RestAndWinSocketClientConfig(:final realtimeUrl) => WebSocketRealtimeClient(
        realtimeUrlString: realtimeUrl,
        session: session,
        deviceTag: deviceTag,
      ),
      GraphqlClientConfig(:final realtimeUrl) => GraphqlRealtimeClient(
        realtimeUrlString: realtimeUrl,
        session: session,
        deviceTag: deviceTag,
      ),
    };
  }
}
