import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/remote.dart';

void main() {
  test('redirects are rejected rather than sending credentials again', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var redirected = false;
    server.listen((request) async {
      if (request.uri.path == '/redirected') {
        redirected = true;
        request.response.write('{}');
      } else {
        request.response.statusCode = HttpStatus.temporaryRedirect;
        request.response.headers.set(HttpHeaders.locationHeader, '/redirected');
      }
      await request.response.close();
    });
    final remote = RemoteClient('http://127.0.0.1:${server.port}', 'test-token');
    await expectLater(remote.getRemote(), throwsFormatException);
    expect(redirected, isFalse);
  });

  test('large recognition responses are rejected', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await request.drain<void>();
      request.response.headers.contentType = ContentType.json;
      request.response.write(jsonEncode({
        'name': List.filled(RemoteClient.maxRecognitionBytes + 1, 'a').join(),
      }));
      try {
        await request.response.close();
      } catch (_) {
        // The client is permitted to cancel an oversized response.
      }
    });
    final remote = RemoteClient('http://127.0.0.1:${server.port}', 'test-token');
    await expectLater(remote.recognize('data:image/png;base64,AAAA'), throwsFormatException);
  });

  test('URL and token validation refuse user info and header newlines', () {
    expect(() => RemoteClient('https://user@example.com', 'test-token').endpoint('sync'), throwsFormatException);
    expect(() => RemoteClient('https://example.com', 'test\ntoken').endpoint('sync'), throwsFormatException);
  });
}
