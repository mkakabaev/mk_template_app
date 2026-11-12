sealed class const BackendClientConfig({required final String realtimeUrl, required final String baseUrl});

final class RestAndWinSocketClientConfig({required super.realtimeUrl, required super.baseUrl})
    extends BackendClientConfig;

final class GraphqlClientConfig({required super.realtimeUrl, required super.baseUrl}) extends BackendClientConfig;

String buildRealtimeUrl(String url, {String? path}) {
  final http = Uri.parse(url);
  final scheme = http.scheme == 'https' ? 'wss' : 'ws';
  return http.replace(scheme: scheme, path: path).toString();
}

String buildBaseUrl(String url, {String? path}) {
  final http = Uri.parse(url);
  return http.replace(path: path).toString();
}
