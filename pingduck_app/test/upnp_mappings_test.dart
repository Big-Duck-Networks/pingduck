import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/features/security/application/upnp_mappings.dart';

String _fixture(String name) => File('test/fixtures/upnp/$name').readAsStringSync();

/// A router on 127.0.0.1: the description at /desc.xml, and [entry] answering
/// the SOAP call for each index (null is the end of the list).
class _Router {
  _Router._(this.server, this.description);
  final HttpServer server;
  String description;
  String? Function(int index) entry = (_) => null;
  String fault = _fixture('fault_713.xml');
  int descriptionStatus = 200;
  final actions = <String>[];
  final bodies = <String>[];
  final paths = <String>[];

  static Future<_Router> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final router = _Router._(server, _fixture('description.xml'));
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      router.paths.add('${request.method} ${request.uri.path}');
      final response = request.response;
      if (request.method == 'GET') {
        response
          ..statusCode = router.descriptionStatus
          ..write(router.description);
      } else {
        final body = await utf8.decodeStream(request);
        router.bodies.add(body);
        router.actions.add(request.headers.value('soapaction') ?? '');
        final index = int.parse(RegExp(r'<NewPortMappingIndex>(\d+)<').firstMatch(body)!.group(1)!);
        final reply = router.entry(index);
        response
          ..statusCode = reply == null ? 500 : 200
          ..write(reply ?? router.fault);
      }
      await response.close();
    });
    return router;
  }

  String get location => 'http://127.0.0.1:${server.port}/desc.xml';

  Future<UpnpResult?> read({String gateway = '127.0.0.1'}) =>
      readPortMappings(gatewayIp: gateway, location: location);
}

void main() {
  test('reads every mapping until the 713 fault, without changing any', () async {
    final router = await _Router.start();
    router.entry = (i) => switch (i) { 0 => _fixture('entry_rdp.xml'), 1 => _fixture('entry_game.xml'), _ => null };

    final result = (await router.read())!;
    expect(result.enabled, isTrue);
    final [rdp, game] = result.mappings;
    expect(
      (rdp.externalPort, rdp.protocol, rdp.internalClient, rdp.internalPort, rdp.enabled),
      (3389, 'TCP', '10.42.0.50', 3389, true),
    );
    expect(rdp.description, 'Remote & Desktop');
    expect((game.externalPort, game.protocol, game.internalPort, game.enabled), (27015, 'UDP', 27016, false));
    expect((game.description, game.leaseDuration), ('', 3600));

    expect(router.paths, ['GET /desc.xml', 'POST /ctl/IPConn', 'POST /ctl/IPConn', 'POST /ctl/IPConn']);
    expect(
      router.actions,
      everyElement('"urn:schemas-upnp-org:service:WANIPConnection:1#GetGenericPortMappingEntry"'),
    );
    expect(router.bodies, everyElement(contains('GetGenericPortMappingEntry')));
  });

  test('an empty list is an answer', () async {
    final router = await _Router.start();
    final result = (await router.read())!;
    expect(result.enabled, isTrue);
    expect(result.mappings, isEmpty);
  });

  test('stops at 128 entries', () async {
    final router = await _Router.start();
    router.entry = (i) => _fixture('entry_rdp.xml').replaceFirst(
          '<NewExternalPort>3389<',
          '<NewExternalPort>${10000 + i}<',
        );
    final result = (await router.read())!;
    expect(result.mappings, hasLength(maxMappings));
    expect(router.bodies, hasLength(maxMappings));
  });

  test('never asks a host that is not the gateway', () async {
    final router = await _Router.start();
    final result = (await router.read(gateway: '10.42.0.1'))!;
    expect(result.enabled, isFalse);
    expect(router.paths, isEmpty);
  });

  test('refuses a control URL or URLBase pointing elsewhere', () async {
    final router = await _Router.start();
    final original = router.description;
    for (final description in [
      original.replaceFirst('/ctl/IPConn', 'http://localhost:${router.server.port}/ctl/IPConn'),
      original.replaceFirst('<specVersion>', '<URLBase>http://10.42.0.99/</URLBase><specVersion>'),
    ]) {
      router.description = description;
      expect((await router.read())!.enabled, isFalse);
    }
    expect(router.paths, everyElement('GET /desc.xml'));
  });

  test('without a location or a WAN service there is nothing to ask', () async {
    final none = (await readPortMappings(gatewayIp: '127.0.0.1'))!;
    expect(none.enabled, isFalse);
    expect(none.mappings, isEmpty);

    final router = await _Router.start();
    router.description = '<root><device/></root>';
    expect((await router.read())!.enabled, isFalse);
  });

  test('a router that fails to answer gives null, so earlier results stand', () async {
    final router = await _Router.start();
    router.fault = router.fault.replaceFirst('>713<', '>501<');
    expect(await router.read(), isNull);

    router.descriptionStatus = 404;
    expect(await router.read(), isNull);
  });

  test('a port nothing listens on means UPnP is off', () async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    final result = await readPortMappings(gatewayIp: '127.0.0.1', location: 'http://127.0.0.1:$port/desc.xml');
    expect(result!.enabled, isFalse);
  });
}
