sealed class BackendClientConfig {
  final String realtimeUrl;
  final String baseUrl;

  const BackendClientConfig({required this.realtimeUrl, required this.baseUrl});
}

final class RestAndWinSocketClientConfig extends BackendClientConfig {
  RestAndWinSocketClientConfig({required super.realtimeUrl, required super.baseUrl});
}

final class GraphqlClientConfig extends BackendClientConfig {
  GraphqlClientConfig({required super.realtimeUrl, required super.baseUrl});
}

String buildRealtimeUrl(String url, {String? path}) {
  final http = Uri.parse(url);
  final scheme = http.scheme == 'https' ? 'wss' : 'ws';
  return http.replace(scheme: scheme, path: path).toString();
}

String buildBaseUrl(String url, {String? path}) {
  final http = Uri.parse(url);
  return http.replace(path: path).toString();
}
