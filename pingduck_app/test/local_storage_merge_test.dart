import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/features/scanner/domain/discovered_device.dart';
import 'package:pingduck_app/features/scanner/domain/remote_device.dart';
import 'package:pingduck_app/features/security/domain/probes.dart';
import 'package:pingduck_app/services/local_storage.dart';

import 'fakes.dart';

void main() {
  late LocalStore store;
  late int net;

  setUp(() async {
    store = memoryStore();
    net = await store.networkFor(key: 'k', cidr: '10.42.0.0/24', gateway: '10.42.0.1');
  });
  tearDown(() => store.close());

  Future<DiscoveredDevice?> device(String ip) async =>
      (await store.devicesOf(net)).where((d) => d.ip == ip).firstOrNull;

  test('fills the MAC and missing names by IP, keeping the user\'s own', () async {
    await store.saveDevices(net, [
      const DiscoveredDevice(
        ip: '10.42.0.5',
        hostname: 'nas.local',
        vendor: 'Private (randomized MAC)',
        sources: {DiscoverySource.icmp},
        customName: 'Big NAS',
        notes: 'rack',
      ),
    ]);
    final written = await store.mergeRemoteDevices(net, [
      RemoteDevice(mac: 'AA:BB:CC:00:00:05', ip: '10.42.0.5', hostname: 'other', vendor: 'Synology', model: 'DS920+'),
    ]);

    expect(written, 1);
    final d = (await device('10.42.0.5'))!;
    expect(d.mac, 'aa:bb:cc:00:00:05');
    expect(d.hostname, 'nas.local', reason: 'a name the phone found wins');
    expect(d.vendor, 'Synology', reason: 'a randomized-MAC placeholder loses');
    expect(d.model, 'DS920+');
    expect(d.customName, 'Big NAS');
    expect(d.notes, 'rack');
    expect(d.sources, {DiscoverySource.icmp, DiscoverySource.agent});
  });

  test('adds devices only the agent sees', () async {
    final seen = DateTime(2026, 10, 12, 9);
    await store.mergeRemoteDevices(net, [
      RemoteDevice(mac: 'aa:bb:cc:00:00:09', ip: '10.42.0.9', vendor: 'Espressif', isKnown: true, lastSeenAt: seen),
    ]);

    final d = (await device('10.42.0.9'))!;
    expect(d.sources, {DiscoverySource.agent});
    expect(d.vendor, 'Espressif');
    expect(d.isKnown, isTrue);
    expect(d.lastSeen, seen);
    expect(d.isOnline, isFalse);
  });

  test('a MAC cached under another IP is not duplicated', () async {
    await store.saveDevices(net, [const DiscoveredDevice(ip: '10.42.0.20', mac: 'aa:bb:cc:00:00:20')]);
    final written = await store.mergeRemoteDevices(net, [RemoteDevice(mac: 'AA:BB:CC:00:00:20', ip: '10.42.0.21')]);

    expect(written, 0);
    expect((await store.devicesOf(net)).map((d) => d.ip), ['10.42.0.20']);
  });

  test('devices without an IP are skipped', () async {
    expect(await store.mergeRemoteDevices(net, [const RemoteDevice(mac: 'aa:bb:cc:00:00:30')]), 0);
  });

  test('the known flag follows the server and survives a scan', () async {
    await store.saveDevices(net, [const DiscoveredDevice(ip: '10.42.0.5')]);
    await store.mergeRemoteDevices(net, [const RemoteDevice(mac: 'aa:bb:cc:00:00:05', ip: '10.42.0.5', isKnown: true)]);
    final cached = (await device('10.42.0.5'))!;
    expect(cached.isKnown, isTrue);

    // A scan report never carries the flag; merging it must not clear it.
    final scanned = cached.merge(const DiscoveredDevice(ip: '10.42.0.5', rttMs: 3, isOnline: true));
    expect(scanned.isKnown, isTrue);

    await store.setKnown(net, 'AA:BB:CC:00:00:05', false);
    expect((await device('10.42.0.5'))!.isKnown, isFalse);
  });

  test('linkedNetworks lists only networks with a monitoring unit', () async {
    final other = await store.networkFor(key: 'k2', cidr: '192.168.1.0/24');
    await store.setRemoteId(other, 'remote-2');
    expect(await store.linkedNetworks(), [(id: other, remoteId: 'remote-2')]);
  });

  test('RemoteDevice.fromRow reads PostgREST rows', () {
    final d = RemoteDevice.fromRow({
      'mac': 'aa:bb:cc:00:00:05',
      'ip': '10.42.0.5/32',
      'hostname': null,
      'vendor': 'TP-Link',
      'model': null,
      'is_known': true,
      'first_seen_at': '2026-10-12T14:38:07.65875+00:00',
      'last_seen_at': '2026-10-12T14:40:05+00:00',
    })!;
    expect(d.ip, '10.42.0.5');
    expect(d.isKnown, isTrue);
    expect(d.lastSeenAt!.toUtc(), DateTime.utc(2026, 10, 12, 14, 40, 5));
    expect(RemoteDevice.fromRow({'mac': null}), isNull);
  });

  test('opening after an older build lowered the version does not add columns twice', () async {
    final dir = await Directory.systemTemp.createTemp('pingduck_cache');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pingduck.sqlite');

    // A v4 database, then an older (v3) build opened it: the version drops,
    // the is_known column stays.
    final v4 = LocalStore(NativeDatabase(file));
    await v4.setSetting('onboarded', '1');
    await v4.customStatement('PRAGMA user_version = 3');
    await v4.close();

    final reopened = LocalStore(NativeDatabase(file));
    addTearDown(reopened.close);
    expect(await reopened.setting('onboarded'), '1');
    final version = await reopened.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), reopened.schemaVersion);
  });

  test('a v5 cache gains labels without losing devices', () async {
    final dir = await Directory.systemTemp.createTemp('pingduck_cache');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pingduck.sqlite');

    // Build today's schema, then strip it back to v5.
    final v5 = LocalStore(NativeDatabase(file));
    final n = await v5.networkFor(key: 'k', cidr: '10.42.0.0/24');
    await v5.saveDevices(n, [const DiscoveredDevice(ip: '10.42.0.5', hostname: 'nas')]);
    for (final c in ['label_brand', 'label_model', 'label_os']) {
      await v5.customStatement('ALTER TABLE devices DROP COLUMN $c');
    }
    await v5.customStatement('DROP TABLE learned_labels');
    await v5.customStatement('PRAGMA user_version = 5');
    await v5.close();

    final reopened = LocalStore(NativeDatabase(file));
    addTearDown(reopened.close);
    expect((await reopened.devicesOf(n)).single.hostname, 'nas');
    await reopened.saveDevices(n, [
      const DiscoveredDevice(ip: '10.42.0.5', hostname: 'nas', label: DeviceLabel(brand: 'Synology')),
    ]);
    await reopened.learn('v=synology', const DeviceLabel(model: 'DS920+'));
    expect((await reopened.devicesOf(n)).single.label, const DeviceLabel(brand: 'Synology'));
    expect(await reopened.learned(), {'v=synology': const DeviceLabel(model: 'DS920+')});
  });

  test('a v6 cache gains the core 0.3 signals, and they round-trip', () async {
    final dir = await Directory.systemTemp.createTemp('pingduck_cache');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pingduck.sqlite');

    final v6 = LocalStore(NativeDatabase(file));
    final n = await v6.networkFor(key: 'k', cidr: '10.42.0.0/24');
    await v6.saveDevices(n, [const DiscoveredDevice(ip: '10.42.0.5', hostname: 'nas')]);
    for (final c in ['netbios', 'txt', 'location']) {
      await v6.customStatement('ALTER TABLE devices DROP COLUMN $c');
    }
    await v6.customStatement('PRAGMA user_version = 6');
    await v6.close();

    final reopened = LocalStore(NativeDatabase(file));
    addTearDown(reopened.close);
    expect((await reopened.devicesOf(n)).single.txt, isEmpty);
    await reopened.saveDevices(n, [
      const DiscoveredDevice(
        ip: '10.42.0.5',
        hostname: 'nas',
        netbios: 'NAS/WORKGROUP',
        txt: {'model': 'DS920+', 'os': 'DSM 7'},
        location: 'http://10.42.0.5:5000/description.xml',
      ),
    ]);
    final d = (await reopened.devicesOf(n)).single;
    expect(d.netbios, 'NAS/WORKGROUP');
    expect(d.txt, {'model': 'DS920+', 'os': 'DSM 7'});
    expect(d.location, 'http://10.42.0.5:5000/description.xml');
  });

  test('a v7 cache gains the community table without losing anything', () async {
    final dir = await Directory.systemTemp.createTemp('pingduck_cache');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pingduck.sqlite');

    final v7 = LocalStore(NativeDatabase(file));
    final n = await v7.networkFor(key: 'k', cidr: '10.42.0.0/24');
    await v7.saveDevices(n, [const DiscoveredDevice(ip: '10.42.0.5', hostname: 'nas')]);
    await v7.learn('v=synology', const DeviceLabel(model: 'DS920+'));
    await v7.customStatement('DROP TABLE community_labels');
    await v7.customStatement('PRAGMA user_version = 7');
    await v7.close();

    final reopened = LocalStore(NativeDatabase(file));
    addTearDown(reopened.close);
    expect((await reopened.devicesOf(n)).single.hostname, 'nas');
    expect(await reopened.learned(), {'v=synology': const DeviceLabel(model: 'DS920+')});
    final now = DateTime.now();
    await reopened.cacheCommunity({'hit': const DeviceLabel(brand: 'HP'), 'miss': null}, now);
    expect(await reopened.cachedCommunityLabels(), {'hit': const DeviceLabel(brand: 'HP')});
    expect(await reopened.communityAskedSince(now.subtract(const Duration(days: 7))), {'hit', 'miss'});
  });

  test('a v8 cache gains the network check tables, and they round-trip', () async {
    final dir = await Directory.systemTemp.createTemp('pingduck_cache');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/pingduck.sqlite');

    final v8 = LocalStore(NativeDatabase(file));
    final n = await v8.networkFor(key: 'k', cidr: '10.42.0.0/24', gateway: '10.42.0.1');
    await v8.saveDevices(n, [const DiscoveredDevice(ip: '10.42.0.5', hostname: 'nas')]);
    for (final c in ['open_ports', 'http_probes', 'ports_scanned_at']) {
      await v8.customStatement('ALTER TABLE devices DROP COLUMN $c');
    }
    for (final c in ['security_checked_at', 'upnp_enabled']) {
      await v8.customStatement('ALTER TABLE networks DROP COLUMN $c');
    }
    await v8.customStatement('DROP TABLE upnp_mappings');
    await v8.customStatement('DROP TABLE dismissed_findings');
    await v8.customStatement('PRAGMA user_version = 8');
    await v8.close();

    final reopened = LocalStore(NativeDatabase(file));
    addTearDown(reopened.close);
    final before = (await reopened.devicesOf(n)).single;
    expect(before.hostname, 'nas');
    expect(before.openPorts, isEmpty);
    expect(before.portsScannedAt, isNull);
    expect((await reopened.securityOf(n)).checkedAt, isNull);

    final at = DateTime(2026, 12, 14, 9, 30);
    await reopened.savePorts(n, '10.42.0.5', {443, 22}, const [HttpProbe(port: 443, status: 200, title: 'DSM')], at);
    await reopened.finishSecurityCheck(n, at, upnpEnabled: true, mappings: const [
      PortMapping(externalPort: 8443, protocol: 'TCP', internalClient: '10.42.0.5', internalPort: 443),
    ]);
    await reopened.dismissFinding(n, 'upnp:TCP:8443', '10.42.0.5:443');

    final d = (await reopened.devicesOf(n)).single;
    expect(d.openPorts, {22, 443});
    expect(d.portsScannedAt, at);
    expect(d.httpProbes.single.title, 'DSM');
    var security = await reopened.securityOf(n);
    expect((security.gateway, security.checkedAt, security.upnpEnabled), ('10.42.0.1', at, true));
    expect(security.mappings.single.internalPort, 443);
    expect(security.dismissed, {'upnp:TCP:8443': '10.42.0.5:443'});

    await reopened.restoreFinding(n, 'upnp:TCP:8443');
    expect((await reopened.securityOf(n)).dismissed, isEmpty);

    // Forgetting the network takes its check results with it.
    await reopened.dismissFinding(n, 'upnp-enabled', 'on');
    await reopened.forgetNetwork(n);
    security = await reopened.securityOf(n);
    expect(security.mappings, isEmpty);
    expect(security.dismissed, isEmpty);
  });
}
