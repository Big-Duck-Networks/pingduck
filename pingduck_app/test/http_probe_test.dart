import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/features/security/application/http_probe.dart';
import 'package:pingduck_app/features/security/domain/probes.dart';

const _loopback = '127.0.0.0/8';
const _fixtures = 'test/fixtures/http_probe';

/// A local web server; [requests] lists the paths it was asked for.
Future<(HttpServer, List<String>)> _serve(FutureOr<void> Function(HttpRequest) handle) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  final requests = <String>[];
  server.listen((r) async {
    requests.add(r.uri.path);
    await handle(r);
  });
  return (server, requests);
}

/// Answers with a fixture: status, headers, blank line, body.
Future<void> _reply(HttpRequest request, String name) async {
  final lines = const LineSplitter().convert(File('$_fixtures/$name.txt').readAsStringSync());
  final response = request.response..statusCode = int.parse(lines.first);
  response.headers.removeAll('server');
  final blank = lines.indexOf('');
  for (final line in lines.sublist(1, blank)) {
    final colon = line.indexOf(':');
    response.headers.set(line.substring(0, colon), line.substring(colon + 1).trim());
  }
  response.write(lines.sublist(blank + 1).join('\n'));
  await response.close();
}

Future<void> _redirect(HttpRequest request, String location) async {
  request.response
    ..statusCode = 302
    ..headers.set('location', location);
  await request.response.close();
}

Future<HttpProbe?> _probe(HttpServer server, {Duration timeout = const Duration(seconds: 2)}) =>
    httpProbe('127.0.0.1', server.port, cidr: _loopback, timeout: timeout);

void main() {
  final expected = jsonDecode(File('$_fixtures/expected.json').readAsStringSync()) as Map<String, dynamic>;

  for (final MapEntry(key: name, value: facts) in expected.entries) {
    test('reads the facts from $name', () async {
      final (server, requests) = await _serve((r) => _reply(r, name));
      final probe = (await _probe(server))!;
      expect(requests, ['/']);
      expect(probe.port, server.port);
      expect(probe.https, isFalse);
      expect({
        'status': probe.status,
        'server': probe.server,
        'authHeader': probe.authHeader,
        'title': probe.title,
        'hasPasswordField': probe.hasPasswordField,
        'redirectedToLogin': probe.redirectedToLogin,
      }, facts);
    });
  }

  test('follows one redirect on the same host and notes that it asks for a login', () async {
    final (server, requests) = await _serve((r) => switch (r.uri.path) {
          '/' => _redirect(r, '/login'),
          _ => _reply(r, 'plain_text'),
        });
    final probe = (await _probe(server))!;
    expect(requests, ['/', '/login']);
    expect(probe.status, 200);
    expect(probe.redirectedToLogin, isTrue);
  });

  test('does not follow a second redirect', () async {
    final (server, requests) = await _serve((r) => _redirect(r, r.uri.path == '/' ? '/a' : '/b'));
    final probe = (await _probe(server))!;
    expect(requests, ['/', '/a']);
    expect(probe.status, 302);
    expect(probe.redirectedToLogin, isFalse);
  });

  test('never follows a redirect to another host', () async {
    final (other, elsewhere) = await _serve((r) => _reply(r, 'plain_text'));
    final (server, _) = await _serve((r) => _redirect(r, 'http://localhost:${other.port}/signin'));
    final probe = (await _probe(server))!;
    expect(elsewhere, isEmpty);
    expect(probe.status, 302);
    expect(probe.redirectedToLogin, isTrue);
  });

  test('refuses addresses outside the scanned network without connecting', () async {
    final (server, requests) = await _serve((r) => _reply(r, 'plain_text'));
    expect(await httpProbe('127.0.0.1', server.port, cidr: '10.42.0.0/24'), isNull);
    expect(await httpProbe('localhost', server.port, cidr: _loopback), isNull);
    expect(requests, isEmpty);
  });

  test('reads no further than 64 KB of a page', () async {
    final (server, _) = await _serve((r) async {
      r.response.write('<title>Big</title>${' ' * (64 * 1024)}<input type="password">');
      await r.response.close();
    });
    final probe = (await _probe(server))!;
    expect(probe.title, 'Big');
    expect(probe.hasPasswordField, isFalse);
  });

  test('a stream that never ends still gives its status', () async {
    final (server, _) = await _serve((r) async {
      r.response
        ..bufferOutput = false
        ..write('<title>Live view</title>');
      await r.response.flush();
    });
    final probe = (await _probe(server, timeout: const Duration(milliseconds: 300)))!;
    expect(probe.status, 200);
    expect(probe.title, 'Live view');
  });

  test('a server that never answers, or none at all, gives nothing', () async {
    final (silent, _) = await _serve((_) {});
    expect(await _probe(silent, timeout: const Duration(milliseconds: 300)), isNull);

    final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = closed.port;
    await closed.close();
    expect(await httpProbe('127.0.0.1', port, cidr: _loopback), isNull);
  });

  test('inCidr', () {
    expect(inCidr('10.42.0.200', '10.42.0.0/24'), isTrue);
    expect(inCidr('10.42.1.1', '10.42.0.0/24'), isFalse);
    expect(inCidr('10.42.1.1', '10.42.0.0/16'), isTrue);
    expect(inCidr('8.8.8.8', '10.42.0.0/24'), isFalse);
    for (final bad in ['nas.local', '10.42.0', '10.42.0.256', '10.42.0.1/32', '']) {
      expect(inCidr(bad, '10.42.0.0/24'), isFalse, reason: bad);
    }
    expect(inCidr('10.42.0.1', 'nonsense'), isFalse);
  });

  test('probes survive storage', () {
    const probe = HttpProbe(port: 80, status: 200, server: 's', title: 't', hasPasswordField: true);
    final back = HttpProbe.decodeList(HttpProbe.encodeList([probe])).single;
    expect(back.toJson(), probe.toJson());
    expect(HttpProbe.decodeList('not json'), isEmpty);
    expect(HttpProbe.decodeList(null), isEmpty);
  });
}
