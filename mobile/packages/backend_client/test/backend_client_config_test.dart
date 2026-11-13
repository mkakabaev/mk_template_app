import 'package:flutter_test/flutter_test.dart';

import 'package:backend_client/backend_client.dart';

void main() {
  group('RestAndWinSocketClientConfig', () {
    test('stores the given urls', () {
      final config = RestAndWinSocketClientConfig(
        baseUrl: 'http://example.com:8000',
        realtimeUrl: 'ws://example.com:8000/ws',
      );

      expect(config, isA<BackendClientConfig>());
      expect(config.baseUrl, 'http://example.com:8000');
      expect(config.realtimeUrl, 'ws://example.com:8000/ws');
    });
  });

  group('GraphqlClientConfig', () {
    test('stores the given urls', () {
      final config = GraphqlClientConfig(
        baseUrl: 'http://example.com:8000/graphql',
        realtimeUrl: 'ws://example.com:8000/graphql',
      );

      expect(config, isA<BackendClientConfig>());
      expect(config.baseUrl, 'http://example.com:8000/graphql');
      expect(config.realtimeUrl, 'ws://example.com:8000/graphql');
    });
  });

  group('buildRealtimeUrl', () {
    test('maps http to ws and https to wss', () {
      expect(buildRealtimeUrl('http://example.com:8000', path: '/ws'), 'ws://example.com:8000/ws');
      expect(buildRealtimeUrl('https://example.com', path: '/graphql'), 'wss://example.com/graphql');
    });

    test('keeps the original path when none is provided', () {
      expect(buildRealtimeUrl('http://example.com:8000/existing'), 'ws://example.com:8000/existing');
    });
  });

  group('buildBaseUrl', () {
    test('replaces the path when provided', () {
      expect(buildBaseUrl('http://example.com:8000', path: '/graphql'), 'http://example.com:8000/graphql');
    });

    test('keeps the original path when none is provided', () {
      expect(buildBaseUrl('http://example.com:8000'), 'http://example.com:8000');
    });
  });
}
