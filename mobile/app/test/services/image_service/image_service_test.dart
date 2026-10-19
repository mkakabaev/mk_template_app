import 'dart:io' show SocketException;

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:app/services/image_service/image_service+impl.dart';

void main() {
  test('retries a busy server and returns the first successful response', () async {
    final script = _script([429, 429, 200]);

    final response = await script.service.get('https://img.test/photo.png');
    addTearDown(response.content.drain<void>);

    expect(response.statusCode, 200);
    expect(script.pending, isEmpty);
  });

  test('stops after the attempt limit while the server stays busy', () async {
    final script = _script(List<int>.filled(8, 429));

    final response = await script.service.get('https://img.test/busy.png');
    addTearDown(response.content.drain<void>);

    expect(response.statusCode, 429);
    expect(script.pending, hasLength(3));
  });

  test('does not retry other HTTP errors', () async {
    final script = _script([404, 200]);

    final response = await script.service.get('https://img.test/missing.png');
    addTearDown(response.content.drain<void>);

    expect(response.statusCode, 404);
    expect(script.pending, [200]);
  });

  test('propagates a transport failure', () async {
    final client = MockClient((request) async => throw const SocketException('down'));
    addTearDown(client.close);
    final service = rateLimitedImageFileServiceForTest(httpClient: client);

    await expectLater(service.get('https://img.test/down.png'), throwsA(isA<SocketException>()));
  });
}

({HttpFileService service, List<int> pending}) _script(List<int> statuses) {
  final pending = List<int>.of(statuses);
  final client = MockClient((request) async {
    return http.Response('body', pending.removeAt(0));
  });
  addTearDown(client.close);
  return (service: rateLimitedImageFileServiceForTest(httpClient: client), pending: pending);
}
