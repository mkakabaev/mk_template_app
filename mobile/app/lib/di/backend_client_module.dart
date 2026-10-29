import 'package:app_runtime/app_runtime.dart';
import 'package:injectable/injectable.dart';

import 'package:backend_client/backend_client.dart';

@module
abstract class BackendClientModule {
  @lazySingleton
  BackendSession backendSession() => BackendSession();

  @lazySingleton
  ClientDeviceTag clientDeviceTag() => ClientDeviceTag();

  @lazySingleton
  ApiClient apiClient(BackendClientConfig config, BackendSession session, ClientDeviceTag deviceTag) {
    return switch (config) {
      RestAndWinSocketClientConfig(:final baseUrl) => RestApiClient(
        endpoint: baseUrl,
        session: session,
        deviceTag: deviceTag,
      ),
      GraphqlClientConfig(:final baseUrl) => GraphqlApiClient(
        endpoint: baseUrl,
        session: session,
        deviceTag: deviceTag,
      ),
    };
  }

  @lazySingleton
  RealtimeClient realtimeClient(
    BackendClientConfig config,
    BackendSession session,
    ClientDeviceTag deviceTag,
    AppRuntime runtime,
  ) {
    return switch (config) {
      RestAndWinSocketClientConfig(:final realtimeUrl) => WebSocketRealtimeClient(
        realtimeUrlString: realtimeUrl,
        session: session,
        deviceTag: deviceTag,
        appResumed: runtime.resumed,
      ),
      GraphqlClientConfig(:final realtimeUrl) => GraphqlRealtimeClient(
        realtimeUrlString: realtimeUrl,
        session: session,
        deviceTag: deviceTag,
        appResumed: runtime.resumed,
      ),
    };
  }
}
