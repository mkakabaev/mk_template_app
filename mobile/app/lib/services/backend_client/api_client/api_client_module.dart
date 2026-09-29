import 'package:app/app_config.dart';
import 'package:app/di/di.dart';
import 'package:app/services/backend_client/api_client/api_client.dart';
import 'package:app/services/backend_client/api_client/graphql/graphql_api_client.dart';
import 'package:app/services/backend_client/api_client/rest/rest_api_client.dart';
import 'package:app/services/backend_client/backend_client_config.dart';

@module
abstract class ApiClientModule {
  @lazySingleton
  ApiClient apiClient(AppConfig config) {
    final bcConfig = config.backendClient;
    return switch (bcConfig) {
      RestAndWinSocketClientConfig() => RestApiClient(endpoint: bcConfig.urlString),
      GraphqlClientConfig() => GraphqlApiClient(endpoint: bcConfig.urlString),
    };
  }
}
