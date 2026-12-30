import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'model.dart';

/// Manually configured single-user endpoint, never follows redirects.
class RemoteClient {
  final String base, token;

  // API snapshots may contain embedded images. Leave room for response metadata.
  static const maxSnapshotBytes = 65 * 1024 * 1024;
  static const maxRecognitionBytes = 1024 * 1024;

  RemoteClient(this.base, this.token);

  Uri endpoint(String route) {
    final parsed = Uri.tryParse(base.trim().replaceFirst(RegExp(r'/+$'), ''));
    if (parsed == null ||
        !parsed.hasAuthority ||
        parsed.host.isEmpty ||
        parsed.userInfo.isNotEmpty ||
        parsed.hasQuery ||
        parsed.hasFragment ||
        !(parsed.scheme == 'https' ||
            (parsed.scheme == 'http' &&
                ['localhost', '127.0.0.1'].contains(parsed.host)))) {
      throw const FormatException(
        'Für entfernte Server ist eine HTTPS-URL erforderlich.',
      );
    }
    if (token.trim().isEmpty || RegExp(r'[\r\n]').hasMatch(token)) {
      throw const FormatException('Server-Token fehlt oder ist ungültig.');
    }
    return Uri.parse('${parsed.toString()}/api/$route');
  }

  Future<Json> _request(String path, {Json? body, bool put = false}) async {
    final uri = endpoint(path);
    final client = http.Client();
    final timeout = Duration(seconds: path == 'recognize' ? 120 : 20);
    final limit = path == 'recognize' ? maxRecognitionBytes : maxSnapshotBytes;
    final request = http.Request(body == null ? 'GET' : (put ? 'PUT' : 'POST'), uri)
      ..followRedirects = false
      ..headers.addAll({
        'Authorization': 'Bearer ${token.trim()}',
        'Content-Type': 'application/json',
      });
    if (body != null) {
      request.body = jsonEncode(body);
    }

    Future<Json> exchange() async {
      final res = await client.send(request);
      if (res.statusCode >= 300 && res.statusCode < 400) {
        throw const FormatException('Server leitet um. Bitte die endgültige HTTPS-Serveradresse einstellen.');
      }
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw FormatException(res.statusCode == 409
            ? 'Synchronisationskonflikt. Keine Daten wurden überschrieben.'
            : 'Serverfehler (${res.statusCode}).');
      }
      if ((res.contentLength ?? 0) > limit) {
        throw const FormatException('Serverantwort ist zu groß.');
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in res.stream) {
        if (bytes.length + chunk.length > limit) {
          throw const FormatException('Serverantwort ist zu groß.');
        }
        bytes.add(chunk);
      }
      final decoded = jsonDecode(utf8.decode(bytes.takeBytes()));
      if (decoded is! Json) throw const FormatException('Ungültige Serverantwort.');
      return decoded;
    }

    try {
      return await exchange().timeout(timeout);
    } finally {
      // Cancels the connection on timeout, rejected redirects or oversized responses.
      client.close();
    }
  }

  Json _remote(Json x) {
    if (x['revision'] is! int ||
        (x['revision'] as int) < 0 ||
        (x['snapshot'] == null && x['revision'] != 0)) {
      throw const FormatException('Ungültige Serverrevision.');
    }
    if (x['snapshot'] != null) validateSnapshot(x['snapshot']);
    return x;
  }

  Future<Json> getRemote() async => _remote(await _request('sync'));

  Future<Json> push(Json snapshot, int expectedRevision) async =>
      _remote(await _request('sync', body: {
        'snapshot': snapshot,
        'expectedRevision': expectedRevision,
      }, put: true));

  Future<Json> recognize(String image) async {
    final x = await _request('recognize', body: {'image': image});
    if (x['name'] is! String ||
        !exerciseTypes.contains(x['type']) ||
        x['notes'] is! String ||
        x['primary'] is! List ||
        x['secondary'] is! List ||
        !(x['primary'] as List).every(muscles.contains) ||
        !(x['secondary'] as List).every(muscles.contains)) {
      throw const FormatException('Ungültiger KI-Vorschlag.');
    }
    return x;
  }
}
