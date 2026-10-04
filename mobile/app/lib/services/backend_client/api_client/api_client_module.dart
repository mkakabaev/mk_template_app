import 'package:app/app_config.dart';
import 'package:app/di/di.dart';

import '../backend_client_config.dart';
import '../backend_session.dart';
import '../client_device_tag.dart';

import 'api_client.dart';
import 'graphql/graphql_api_client.dart';
import 'rest/rest_api_client.dart';

@module
abstract class ApiClientModule {
  @lazySingleton
  ApiClient apiClient(AppConfig config, BackendSession session, ClientDeviceTag deviceTag) {
    final bcConfig = config.backendClient;
    return switch (bcConfig) {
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
}
