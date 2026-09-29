import 'package:app/app_config.dart';
import 'package:app/di/di.dart';

import '../api_client/api_client.dart';
import '../backend_client_config.dart';

import 'realtime_client.dart';
import 'web_socket/websocket_realtime_client.dart';

@module
abstract class RealtimeClientModule {
  @lazySingleton
  RealtimeClient realtimeClient(AppConfig config, ApiClient apiClient) {
    final backendClient = config.backendClient;
    return switch (backendClient) {
      RestAndWinSocketClientConfig() || GraphqlClientConfig() => WebSocketRealtimeClient(
        realtimeUrlString: backendClient.realtimeUrlString,
        apiClient: apiClient,
      ),
    };
  }
}
