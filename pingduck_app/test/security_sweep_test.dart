import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/core/ffi/scanner_bridge.dart';
import 'package:pingduck_app/features/scanner/application/scan_controller.dart';
import 'package:pingduck_app/features/scanner/domain/discovered_device.dart';
import 'package:pingduck_app/features/security/application/security_sweep.dart';
import 'package:pingduck_app/features/security/application/upnp_mappings.dart';
import 'package:pingduck_app/features/security/domain/port_catalog.dart';
import 'package:pingduck_app/features/security/domain/probes.dart';
import 'package:pingduck_app/services/local_storage.dart';

import 'fakes.dart';

/// Open ports per IP; [gate] holds every port scan until it completes.
class _Bridge extends FakeBridge {
  final openByIp = <String, Set<int>>{};
  final scanned = <String>[];
  final failing = <String>{};
  Completer<void>? gate;
  int running = 0, mostAtOnce = 0;
  Duration? timeoutUsed;

  @override
  Future<Set<int>> openPorts(String ip, List<int> ports, {Duration timeout = const Duration(milliseconds: 800)}) async {
    scanned.add(ip);
    probedPorts = ports;
    timeoutUsed = timeout;
    mostAtOnce = ++running > mostAtOnce ? running : mostAtOnce;
    await (gate?.future ?? Future<void>.delayed(Duration.zero));
    running--;
    if (failing.contains(ip)) throw const ScanFailure(ScanFailureKind.other, 'socket error');
    return openByIp[ip] ?? {};
  }
}

void main() {
  late _Bridge bridge;
  late LocalStore store;
  late int net;
  late List<(String, int)> probed;
  late List<String?> asked;
  late FakeQuota quota;
  UpnpResult? upnp;

  const gatewayLocation = 'http://10.42.0.1:5000/desc.xml';

  Future<ProviderContainer> container(List<DiscoveredDevice> devices) async {
    net = await store.networkFor(key: testLan.key, cidr: testLan.cidr, gateway: testLan.gateway);
    await store.saveDevices(net, devices);
    final c = ProviderContainer(overrides: [
      scannerBridgeProvider.overrideWithValue(bridge),
      localStoreProvider.overrideWithValue(store),
      scanQuotaProvider.overrideWithValue(quota),
      restoredScanProvider.overrideWithValue(
        ScanState(lan: testLan, networkId: net, devices: {for (final d in devices) d.ip: d}),
      ),
      httpProberProvider.overrideWithValue((ip, port, {required cidr}) async {
        probed.add((ip, port));
        return HttpProbe(port: port, status: 200, title: 'page');
      }),
      mappingReaderProvider.overrideWithValue(({required gatewayIp, location, cancelled}) async {
        asked.add(location);
        return upnp;
      }),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    bridge = _Bridge();
    store = memoryStore();
    probed = [];
    asked = [];
    quota = FakeQuota();
    upnp = const UpnpResult(
      enabled: true,
      mappings: [PortMapping(externalPort: 3389, protocol: 'TCP', internalClient: '10.42.0.5', internalPort: 3389)],
    );
  });
  tearDown(() => store.close());

  final router = dev('10.42.0.1');

  test('checks every online device, probes its web ports and reads the mappings', () async {
    final gateway = DiscoveredDevice(ip: '10.42.0.1', isOnline: true, location: gatewayLocation);
    bridge.openByIp['10.42.0.1'] = {80, 22};
    bridge.openByIp['10.42.0.5'] = {23, 8080, 9200};
    final c = await container([
      gateway,
      dev('10.42.0.5'),
      dev('10.42.0.6').offline(),
      dev('192.168.9.9'), // not on this network
    ]);

    await c.read(securitySweepProvider.notifier).run();

    final state = c.read(securitySweepProvider);
    expect((state.phase, state.checked, state.total, state.routerUnread), (SweepPhase.done, 2, 2, false));
    expect(bridge.scanned.toSet(), {'10.42.0.1', '10.42.0.5'});
    expect(bridge.probedPorts, securityPorts);
    expect(bridge.timeoutUsed, const Duration(milliseconds: 600));
    expect(probed.toSet(), {('10.42.0.1', 80), ('10.42.0.5', 8080), ('10.42.0.5', 9200)});
    expect(asked, [gatewayLocation]);
    expect(quota.claims + quota.automaticClaims, 0, reason: 'a check costs no scan');

    final onScreen = c.read(scanControllerProvider).devices['10.42.0.5']!;
    expect(onScreen.openPorts, {23, 8080, 9200});
    final stored = (await store.devicesOf(net)).firstWhere((d) => d.ip == '10.42.0.5');
    expect(stored.openPorts, {23, 8080, 9200});
    expect(stored.httpProbes.map((p) => p.port), [8080, 9200]);
    expect(stored.portsScannedAt, onScreen.portsScannedAt);

    final security = await store.securityOf(net);
    expect(security.checkedAt, stored.portsScannedAt);
    expect(security.upnpEnabled, isTrue);
    expect(security.mappings.single.externalPort, 3389);
  });

  test('an unreadable router keeps what it said before', () async {
    final c = await container([router]);
    await c.read(securitySweepProvider.notifier).run();
    upnp = null;
    await c.read(securitySweepProvider.notifier).run();

    expect(c.read(securitySweepProvider).routerUnread, isTrue);
    expect((await store.securityOf(net)).mappings, hasLength(1));

    upnp = UpnpResult.off;
    await c.read(securitySweepProvider.notifier).run();
    final security = await store.securityOf(net);
    expect(security.upnpEnabled, isFalse);
    expect(security.mappings, isEmpty);
  });

  test('checks six devices at a time and reports progress', () async {
    bridge.gate = Completer();
    final c = await container([for (var i = 2; i < 22; i++) dev('10.42.0.$i')]);
    final seen = <int>[];
    c.listen(securitySweepProvider, (_, s) => seen.add(s.checked));

    final run = c.read(securitySweepProvider.notifier).run();
    await pumpEventQueue();
    expect(bridge.running, 6);
    expect(c.read(securitySweepProvider).total, 20);
    bridge.gate!.complete();
    await run;

    expect(bridge.mostAtOnce, 6);
    expect(bridge.scanned, hasLength(20));
    expect(seen.last, 20);
  });

  test('cancelling stops the check and records no completed one', () async {
    bridge.gate = Completer();
    final c = await container([for (var i = 2; i < 22; i++) dev('10.42.0.$i')]);
    final run = c.read(securitySweepProvider.notifier).run();
    await pumpEventQueue();

    c.read(securitySweepProvider.notifier).cancel();
    expect(c.read(securitySweepProvider).phase, SweepPhase.cancelled);
    bridge.gate!.complete();
    await run;

    expect(bridge.scanned, hasLength(6), reason: 'nothing new was started');
    expect(asked, isEmpty);
    expect(c.read(securitySweepProvider).phase, SweepPhase.cancelled);
    expect((await store.securityOf(net)).checkedAt, isNull);
  });

  test('a device whose ports cannot be scanned keeps its earlier result', () async {
    final earlier = DateTime(2026, 12, 1);
    bridge.failing.add('10.42.0.5');
    final c = await container([
      dev('10.42.0.5').copyWith(openPorts: {23}, portsScannedAt: earlier),
      dev('10.42.0.6'),
    ]);
    await c.read(securitySweepProvider.notifier).run();

    expect(c.read(securitySweepProvider).phase, SweepPhase.done);
    final kept = (await store.devicesOf(net)).firstWhere((d) => d.ip == '10.42.0.5');
    expect(kept.openPorts, {23});
    expect(kept.portsScannedAt, earlier);
  });

  test('refuses to run away from the network on screen', () async {
    bridge.lan = const LanInfo(ip: '192.168.1.2', cidr: '192.168.1.0/24', gateway: '192.168.1.1');
    final c = await container([dev('10.42.0.5')]);
    await c.read(securitySweepProvider.notifier).run();

    expect(c.read(securitySweepProvider).phase, SweepPhase.failed);
    expect(c.read(securitySweepProvider).error, contains('Scan this network'));
    expect(bridge.scanned, isEmpty);
  });

  test('needs online devices', () async {
    final c = await container([dev('10.42.0.5').offline()]);
    await c.read(securitySweepProvider.notifier).run();
    expect(c.read(securitySweepProvider).phase, SweepPhase.failed);
    expect(bridge.scanned, isEmpty);
  });

  test('stops when another network comes up', () async {
    bridge.gate = Completer();
    final c = await container([dev('10.42.0.5')]);
    final run = c.read(securitySweepProvider.notifier).run();
    await pumpEventQueue();

    await c.read(scanControllerProvider.notifier).forgetNetwork(net);
    expect(c.read(securitySweepProvider).phase, SweepPhase.idle);
    bridge.gate!.complete();
    await run;

    expect(asked, isEmpty);
    expect(c.read(securitySweepProvider).phase, SweepPhase.idle);
  });

  test('a later scan keeps what the check found', () async {
    bridge.openByIp['10.42.0.5'] = {23};
    final c = await container([dev('10.42.0.5')]);
    await c.read(securitySweepProvider.notifier).run();
    final found = c.read(scanControllerProvider).devices['10.42.0.5']!;

    final merged = found.offline().merge(dev('10.42.0.5', rtt: 2));
    expect(merged.openPorts, {23});
    expect(merged.portsScannedAt, found.portsScannedAt);
    await store.saveDevices(net, [dev('10.42.0.5')]);
    expect((await store.devicesOf(net)).single.openPorts, {23}, reason: 'a report without a check clears nothing');
  });
}
