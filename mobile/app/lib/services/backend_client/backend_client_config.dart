sealed class BackendClientConfig {
  final String realtimeUrlString;

  const BackendClientConfig({required this.realtimeUrlString});
}

final class RestAndWinSocketClientConfig extends BackendClientConfig {
  final String urlString;

  const RestAndWinSocketClientConfig({required this.urlString, required super.realtimeUrlString});
}

final class GraphqlClientConfig extends BackendClientConfig {
  final String urlString;

  const GraphqlClientConfig({required this.urlString, required super.realtimeUrlString});

  factory GraphqlClientConfig.fromApiBaseUrl(String apiBaseUrl, {required String realtimeUrlString}) {
    return GraphqlClientConfig(
      urlString: Uri.parse(apiBaseUrl).replace(path: '/graphql').toString(),
      realtimeUrlString: realtimeUrlString,
    );
  }
}
