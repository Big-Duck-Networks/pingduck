import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/features/recognition/recognition.dart';
import 'package:pingduck_app/features/scanner/domain/device_kind.dart';
import 'package:pingduck_app/features/scanner/domain/discovered_device.dart';
import 'package:pingduck_app/features/security/domain/checks.dart';
import 'package:pingduck_app/features/security/domain/port_catalog.dart';
import 'package:pingduck_app/features/security/domain/probes.dart';

const _router = '10.42.0.1';

SnapshotDevice _device(
  Set<int> ports, {
  String ip = '10.42.0.20',
  DeviceKind kind = DeviceKind.unknown,
  List<HttpProbe> probes = const [],
  Recognition recognition = const Recognition(),
  bool checked = true,
}) =>
    SnapshotDevice(
      DiscoveredDevice(ip: ip, hostname: 'box-${ip.split('.').last}', openPorts: ports, httpProbes: probes),
      kind: kind,
      recognition: recognition,
      checked: checked,
    );

SnapshotDevice _gateway(Set<int> ports, {List<HttpProbe> probes = const []}) =>
    _device(ports, ip: _router, kind: DeviceKind.gateway, probes: probes);

List<Finding> _check(
  List<SnapshotDevice> devices, {
  List<PortMapping> mappings = const [],
  bool upnp = false,
}) =>
    evaluate(NetworkSnapshot(devices: devices, mappings: mappings, gatewayIp: _router, upnpEnabled: upnp));

Map<String, Severity> _found(List<Finding> findings) => {for (final f in findings) f.key: f.severity};

const _openPage = HttpProbe(port: 80, status: 200, title: 'Settings');

PortMapping _mapping(int external, int internal, {String to = '10.42.0.20', bool enabled = true}) => PortMapping(
      externalPort: external,
      protocol: 'TCP',
      internalClient: to,
      internalPort: internal,
      enabled: enabled,
    );

void main() {
  test('nothing open is nothing to report', () {
    expect(_check([_device({}), _device({80, 443, 22})]), isEmpty);
  });

  test('Telnet on any device is high', () {
    final f = _check([_device({23})]).single;
    expect((f.key, f.severity), ('port:10.42.0.20:23', Severity.high));
    expect(f.title, 'Telnet is open on box-20');
    expect(f.deviceId, '10.42.0.20');
    expect(f.why, isNotEmpty);
    expect(f.fix, isNotEmpty);
  });

  test('the router: Telnet is high, SSH and TR-069 medium', () {
    expect(_found(_check([_gateway({22, 23, 7547})])), {
      'port:10.42.0.1:23': Severity.high,
      'port:10.42.0.1:22': Severity.medium,
      'port:10.42.0.1:7547': Severity.medium,
    });
    expect(_check([_device({22, 7547})]), isEmpty, reason: 'only a concern on the router');
  });

  test('a database is high without a sign of a login, else medium', () {
    for (final port in databasePorts) {
      expect(_found(_check([_device({port})])), {'port:10.42.0.20:$port': Severity.high}, reason: '$port');
    }
    final asked = _check([
      _device({9200}, probes: const [HttpProbe(port: 9200, status: 401, authHeader: true)]),
    ]);
    expect(asked.single.severity, Severity.medium);
  });

  test('RDP, VNC and FTP are medium', () {
    expect(_found(_check([_device({3389, 5900, 21})])), {
      'port:10.42.0.20:3389': Severity.medium,
      'port:10.42.0.20:5900': Severity.medium,
      'port:10.42.0.20:21': Severity.medium,
    });
  });

  test('a web page without a login, on the kinds of device that should have one', () {
    for (final kind in [DeviceKind.iot, DeviceKind.printer, DeviceKind.network]) {
      final f = _check([_device({80}, kind: kind, probes: const [_openPage])]).single;
      expect((f.key, f.severity, f.port), ('web:10.42.0.20', Severity.medium, 80), reason: kind.name);
      expect(f.fix, contains('http://10.42.0.20:80'));
    }
    // A camera, known by its stream.
    final camera = _check([_device({80, 554}, probes: const [_openPage])]);
    expect(camera.map((f) => f.key), contains('web:10.42.0.20'));
    expect(_check([_device({80}, kind: DeviceKind.workstation, probes: const [_openPage])]), isEmpty);
  });

  test('a page that asks who you are is not reported', () {
    for (final page in const [
      HttpProbe(port: 80, status: 200, authHeader: true),
      HttpProbe(port: 80, status: 200, hasPasswordField: true),
      HttpProbe(port: 80, status: 200, redirectedToLogin: true),
      HttpProbe(port: 80, status: 200, title: 'Sign in'),
      HttpProbe(port: 80, status: 401),
      HttpProbe(port: 80, status: 302),
    ]) {
      expect(_check([_device({80}, kind: DeviceKind.iot, probes: [page])]), isEmpty, reason: '${page.toJson()}');
    }
  });

  test('MQTT is medium', () {
    expect(_found(_check([_device({1883})])), {'port:10.42.0.20:1883': Severity.medium});
    expect(_check([_device({8883})]), isEmpty);
  });

  test('SMB is medium except where file sharing belongs', () {
    expect(_found(_check([_device({445}, kind: DeviceKind.iot)])), {'port:10.42.0.20:445': Severity.medium});
    for (final fine in [
      _device({445}, kind: DeviceKind.nas),
      _device({445}, kind: DeviceKind.workstation),
      _device({135, 445}),
      _device({445}, recognition: const Recognition(os: OperatingSystem('Windows', confidence: Confidence.likely))),
    ]) {
      expect(_check([fine]), isEmpty);
    }
  });

  test('a mapping to a risky port is high, any other medium and names the device', () {
    final findings = _check(
      [_device({})],
      mappings: [_mapping(3389, 3389), _mapping(2222, 22), _mapping(27015, 27015), _mapping(8080, 80, to: '10.42.0.9')],
    );
    expect(_found(findings), {
      'upnp:TCP:3389': Severity.high,
      'upnp:TCP:2222': Severity.high,
      'upnp:TCP:27015': Severity.medium,
      'upnp:TCP:8080': Severity.medium,
    });
    final game = findings.firstWhere((f) => f.port == 27015);
    expect(game.title, 'box-20 has a port open to the internet');
    expect(game.deviceId, '10.42.0.20');
    expect(findings.firstWhere((f) => f.port == 8080).title, contains('10.42.0.9'));
    for (final port in [23, 445, 5900, 3306, 6379]) {
      expect(_check([], mappings: [_mapping(port, port)]).single.severity, Severity.high, reason: '$port');
    }
    expect(_check([], mappings: [_mapping(3389, 3389, enabled: false)]), isEmpty);
  });

  test('UPnP on the router is worth knowing', () {
    final f = _check([], upnp: true).single;
    expect((f.key, f.severity), ('upnp-enabled', Severity.info));
  });

  test("the router's admin page over plain HTTP only is worth knowing", () {
    const login = HttpProbe(port: 80, status: 200, hasPasswordField: true);
    expect(_found(_check([_gateway({80}, probes: const [login])])), {'router-http:10.42.0.1': Severity.info});
    expect(_check([_gateway({80, 443}, probes: const [login])]), isEmpty);
    expect(
      _check([_gateway({80}, probes: const [HttpProbe(port: 80, status: 200, hasPasswordField: true, https: true)])]),
      isEmpty,
      reason: 'it redirects to HTTPS',
    );
    expect(_check([_device({80}, probes: const [login])]), isEmpty, reason: 'not the router');
  });

  test('a camera stream is worth knowing', () {
    expect(_found(_check([_device({554})])), {'port:10.42.0.20:554': Severity.info});
  });

  test('devices the last check did not reach are left out', () {
    expect(_check([_device({23}, checked: false)]), isEmpty);
  });

  test('worst findings come first', () {
    final findings = _check([_device({23, 554, 3389})]);
    expect(findings.map((f) => f.severity), [Severity.high, Severity.medium, Severity.info]);
  });

  test('a dismissed finding stays expected until its facts change', () {
    var findings = _check([], mappings: [_mapping(27015, 27015)]);
    final dismissed = {findings.single.key: findings.single.facts};

    var split = splitDismissed(findings, dismissed);
    expect(split.active, isEmpty);
    expect(split.expected, hasLength(1));

    // The same external port now leads to another device.
    findings = _check([], mappings: [_mapping(27015, 27015, to: '10.42.0.99')]);
    split = splitDismissed(findings, dismissed);
    expect(split.active, hasLength(1));
    expect(split.expected, isEmpty);
  });

  test('a dismissed web finding comes back when another port opens up', () {
    List<Finding> pages(List<int> ports) => _check([
          _device(ports.toSet(), kind: DeviceKind.iot, probes: [for (final p in ports) HttpProbe(port: p, status: 200)]),
        ]);
    final before = pages([80]).single;
    expect(splitDismissed(pages([80]), {before.key: before.facts}).active, isEmpty);
    expect(splitDismissed(pages([80, 8080]), {before.key: before.facts}).active, hasLength(1));
  });

  test('text from the network is flattened and shortened', () {
    final f = _check([], mappings: [
      PortMapping(
        externalPort: 1,
        protocol: 'TCP',
        internalClient: '10.42.0.9',
        internalPort: 1,
        description: 'a\n\n${'b' * 200}',
      ),
    ]).single;
    expect(f.why, isNot(contains('\n')));
    expect(f.why.length, lessThan(200));
  });

  test('the sweep tries about forty ports, all of them named', () {
    expect(securityPorts, hasLength(39));
    expect(securityPorts.toSet(), hasLength(39));
    for (final port in [...securityPorts, ...quickScanPorts, ...webPorts]) {
      expect(portInfo(port).service, isNot('TCP'), reason: '$port');
    }
    expect(portCatalog.map((p) => p.port).toSet(), hasLength(portCatalog.length));
  });
}
