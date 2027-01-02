import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vow/core/firebase/backend_relay.dart';

void main() {
  late HttpServer backend;
  late BackendRelay relay;
  late HttpClient client;
  late int port;
  late Future<void> Function(HttpRequest request) answer;

  setUp(() async {
    backend = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
      ..listen((request) => answer(request));
    relay = BackendRelay(
      Uri.parse('http://127.0.0.1:${backend.port}'),
      client: HttpClient(),
    );
    port = await relay.listen(RelayedService.storage, 0);
    client = HttpClient();
  });

  tearDown(() async {
    client.close(force: true);
    await relay.close();
    await backend.close(force: true);
  });

  test('passes on method, path, query, headers and body', () async {
    late String seen;
    late HttpHeaders headers;
    answer = (request) async {
      headers = request.headers;
      final body = await utf8.decodeStream(request);
      seen = '${request.method} ${request.uri} $body';
      request.response
        ..statusCode = 201
        ..headers.set('x-goog-upload-status', 'active')
        ..write('tamam');
      await request.response.close();
    };

    final request = await client.post(
      '127.0.0.1',
      port,
      '/v0/b/x/o?name=a%2Fb.jpg',
    );
    request.headers.set('authorization', 'Firebase token');
    request.add(utf8.encode('fotoğraf'));
    final response = await request.close();

    expect(seen, 'POST /v0/b/x/o?name=a%2Fb.jpg fotoğraf');
    expect(headers.value('authorization'), 'Firebase token');
    expect(headers.value(BackendRelay.serviceHeader), 'storage');
    expect(response.statusCode, 201);
    expect(response.headers.value('x-goog-upload-status'), 'active');
    expect(await utf8.decodeStream(response), 'tamam');
  });

  test('keeps an encoded slash in the path', () async {
    late String path;
    answer = (request) async {
      path = request.uri.toString();
      await request.response.close();
    };

    final request = await client.get(
      '127.0.0.1',
      port,
      '/v0/b/x/o/avatars%2Fali%2Favatar.jpg?alt=media',
    );
    await (await request.close()).drain<void>();

    expect(path, '/v0/b/x/o/avatars%2Fali%2Favatar.jpg?alt=media');
  });

  test('answers 502 when the backend is down', () async {
    await backend.close(force: true);

    final request = await client.get('127.0.0.1', port, '/');
    final response = await request.close();

    expect(response.statusCode, HttpStatus.badGateway);
  });
}
