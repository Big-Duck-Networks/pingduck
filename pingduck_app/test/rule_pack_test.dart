import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/features/recognition/fingerprint.dart';
import 'package:pingduck_app/features/recognition/recognition.dart';
import 'package:pingduck_app/features/recognition/rule_pack.dart';
import 'package:pingduck_app/features/scanner/domain/device_kind.dart';
import 'package:pingduck_app/features/scanner/domain/discovered_device.dart';
import 'package:pingduck_app/features/security/domain/probes.dart';

/// Devices as core 0.3 reported them on the test LAN (10.42.0.0/24), with
/// names and identifiers scrubbed.
DiscoveredDevice device({
  String? hostname,
  String? vendor,
  String? model,
  int? ttl,
  List<String> services = const [],
  String? netbios,
  Map<String, String> txt = const {},
  Set<int> openPorts = const {},
  List<HttpProbe> httpProbes = const [],
  Set<DiscoverySource> sources = const {DiscoverySource.icmp},
}) => DiscoveredDevice(
  ip: '10.42.0.9',
  hostname: hostname,
  vendor: vendor,
  model: model,
  ttl: ttl,
  services: services,
  netbios: netbios,
  txt: txt,
  openPorts: openPorts,
  httpProbes: httpProbes,
  sources: sources,
  isOnline: true,
);

Recognition recognize(DiscoveredDevice d) => Recognizer.of(d, DeviceKind.of(d));

/// A minimal valid pack with [signals] as its only rules.
String pack(List<Object?> signals, {int schema = 1, int version = 1, Map<String, Object?>? extra}) => jsonEncode({
  'schema': schema,
  'version': version,
  'tables': {'signals': signals, ...?extra},
});

Map<String, Object?> rule(Map<String, String> when, Map<String, String> set, {String confidence = 'likely'}) => {
  'when': when,
  'set': set,
  'confidence': confidence,
};

void main() {
  group('bundled pack', () {
    test('parses and holds every table', () {
      final p = RulePack.parse(File(RulePack.bundledAsset).readAsStringSync());
      expect(p.version, greaterThanOrEqualTo(1));
      expect(p.brand, isNotEmpty);
      expect(p.module, isNotEmpty);
      expect(p.family, isNotEmpty);
      expect(p.appleModels['MacBookPro'], 'MacBook Pro');
      expect(p.signals, isNotEmpty);
    });

    test('is the active pack in tests, as in the app', () {
      expect(RulePack.active.version, greaterThanOrEqualTo(1));
      expect(RulePack.active.brandOf('lcfc(hefei) electronics technology co., ltd'), 'Lenovo');
      expect(RulePack.active.moduleOf('espressif inc.'), 'Espressif');
    });
  });

  group('a bad pack is refused whole', () {
    void refused(String source, String why) => expect(() => RulePack.parse(source), throwsFormatException, reason: why);

    test('each kind of mistake', () {
      final ok = rule({'service': r'^_x\.'}, {'brand': 'X'});
      expect(RulePack.parse(pack([ok])).signals, hasLength(1));

      refused('{', 'not JSON');
      refused('[]', 'not an object');
      refused(pack([ok], schema: 2), 'another schema');
      refused(pack([ok], version: 0), 'version below 1');
      refused(pack([ok], extra: {'ports': []}), 'unknown table');
      refused(
        pack([
          ok,
          rule({'colour': 'red'}, {'brand': 'X'}),
        ]),
        'unknown field',
      );
      refused(
        pack([
          rule({'txt:': 'x'}, {'brand': 'X'}),
        ]),
        'txt: without a key',
      );
      refused(
        pack([
          rule({'service': '('}, {'brand': 'X'}),
        ]),
        'bad regex',
      );
      refused(
        pack([
          rule({'service': 'a' * 201}, {'brand': 'X'}),
        ]),
        'pattern too long',
      );
      refused(
        pack([
          rule({'service': 'x'}, {'price': '1'}),
        ]),
        'unknown output',
      );
      refused(
        pack([
          rule({'service': 'x'}, {'kind': 'toaster'}),
        ]),
        'unknown kind',
      );
      refused(
        pack([
          rule({'service': 'x'}, {'brand': 'X'}, confidence: 'sure'),
        ]),
        'unknown confidence',
      );
      refused(
        pack([
          rule({}, {'brand': 'X'}),
        ]),
        'empty when',
      );
      refused(
        pack([
          rule({'service': 'x'}, {}),
        ]),
        'empty set',
      );
      refused(
        pack([
          {...ok, 'extra': 1},
        ]),
        'unknown key on a rule',
      );
      refused(
        pack(
          [ok],
          extra: {
            'appleModels': {'Mac': 1},
          },
        ),
        'apple model not a name',
      );
      refused(pack(List.filled(RulePack.maxRules + 1, ok)), 'too many rules');
      refused(' ' * (RulePack.maxBytes + 1), 'too large');
    });

    test('a note on a rule is allowed and ignored', () {
      final p = RulePack.parse(
        pack([
          {
            ...rule({'service': 'x'}, {'brand': 'X'}),
            'note': 'why this rule exists',
          },
        ]),
      );
      expect(p.signals, hasLength(1));
    });
  });

  group('signal rules', () {
    test('every condition must match; \$1 is the first group of the first one', () {
      final p = RulePack.parse(
        pack([
          rule({'txt:md': r'^(\w+) Speaker$', 'ttl': r'^64$'}, {'model': r'$1 speaker', 'brand': r'$9'}),
        ]),
      );
      final hit = p.match(device(txt: {'md': 'Acme Speaker'}, ttl: 60));
      expect(hit.single.set, {'model': 'Acme speaker'}, reason: 'an empty group drops the output');
      expect(p.match(device(txt: {'md': 'Acme Speaker'}, ttl: 120)), isEmpty);
      expect(p.match(device(txt: {'md': 'Acme Lamp'}, ttl: 60)), isEmpty);
    });

    test('any service can match; patterns ignore case', () {
      final p = RulePack.parse(
        pack([
          rule({'service': r'^_HUE\.'}, {'brand': 'Hue'}),
        ]),
      );
      expect(p.match(device(services: ['_http._tcp', '_hue._tcp'])), hasLength(1));
    });

    test('the vendor of a private MAC never matches', () {
      final p = RulePack.parse(
        pack([
          rule({'vendor': 'private'}, {'brand': 'X'}),
        ]),
      );
      expect(p.match(device(vendor: 'Private (randomized MAC)')), isEmpty);
    });

    test('fields for later milestones parse but never match yet', () {
      final p = RulePack.parse(
        pack([
          rule({'dhcp.vendor': '^android-dhcp-'}, {'os': 'Android'}),
        ]),
      );
      expect(p.match(device()), isEmpty);
    });

    test('open ports and HTTP probe fields match any value', () {
      final p = RulePack.parse(
        pack([
          rule({'port': r'^9100$'}, {'kind': 'printer'}),
          rule({'http.title': r'proxmox'}, {'brand': 'Proxmox'}, confidence: 'known'),
          rule({'http.server': r'^microsoft-iis'}, {'os': 'Windows'}, confidence: 'known'),
        ]),
      );
      expect(p.match(device(openPorts: {80, 9100})).single.set, {'kind': 'printer'});
      expect(
        p.match(device(httpProbes: const [HttpProbe(port: 8006, status: 200, title: 'pve - Proxmox Virtual Environment')])).single.set,
        {'brand': 'Proxmox'},
      );
      expect(
        p.match(device(httpProbes: const [HttpProbe(port: 80, status: 200, server: 'Microsoft-IIS/10.0')])).single.set,
        {'os': 'Windows'},
      );
    });
  });

  group('recognition from the new signals', () {
    test('Google Nest Mini: model from its mDNS TXT md', () {
      final r = recognize(
        device(
          vendor: 'Google, Inc.',
          ttl: 64,
          services: ['_googlecast._tcp'],
          txt: {'md': 'Google Nest Mini'},
          sources: {DiscoverySource.mdns},
        ),
      );
      expect(r.brand, const Fact('Google', Confidence.known), reason: 'it named its model, so the vendor is its brand');
      expect(r.model, const Fact('Nest Mini', Confidence.known));
      expect(r.family, const Fact('Nest', Confidence.known));
    });

    test('HP printer: model from TXT product when the core gave none', () {
      final r = recognize(
        device(vendor: 'HP Inc.', txt: {'product': '(HP OfficeJet Pro 9010 series)'}, services: ['_ipp._tcp']),
      );
      expect(r.model, const Fact('OfficeJet Pro 9010 series', Confidence.known));
      expect(r.family?.value, 'OfficeJet Pro');
    });

    test('Mac: Apple model identifier from rpMd and the macOS version from osxvers', () {
      final r = recognize(
        device(
          hostname: 'studio.local',
          ttl: 64,
          services: ['_companion-link._tcp'],
          txt: {'rpMd': 'MacBookAir10,1', 'osxvers': '23'},
          sources: {DiscoverySource.mdns},
        ),
      );
      expect(r.brand, const Fact('Apple', Confidence.known));
      expect(r.model, const Fact('MacBook Air', Confidence.known));
      expect(r.os?.name, 'macOS');
      expect(r.os?.version, '14');
      expect(r.os?.isGuess, isFalse);
    });

    test('a phone with a private MAC announcing Continuity is likely Apple', () {
      final r = recognize(device(vendor: 'Private (randomized MAC)', services: ['_companion-link._tcp']));
      expect(r.brand, const Fact('Apple', Confidence.likely));
    });

    test('Windows PC: NetBIOS answer with a Windows TTL', () {
      final r = recognize(device(vendor: 'Intel Corporate', ttl: 128, netbios: 'DC01/WMG'));
      expect(r.os?.name, 'Windows');
      expect(r.os?.isGuess, isTrue);
    });

    test('Windows PC: default computer name over NetBIOS without a hostname', () {
      final r = recognize(device(ttl: 64, netbios: 'DESKTOP-4F2K9QZ/WORKGROUP'));
      expect(r.os?.name, 'Windows');
    });

    test('a self-described OS beats the hostname guess', () {
      final r = recognize(device(hostname: 'desktop-4f2k9qz', txt: {'osxvers': '24'}));
      expect(r.os?.name, 'macOS');
      expect(r.os?.version, '15');
    });

    test('ESPHome: OS and kind from its service', () {
      final d = device(vendor: 'Espressif Inc.', services: ['_esphomelib._tcp']);
      expect(recognize(d).os?.name, 'ESPHome');
      expect(recognize(d).module?.value, 'Espressif');
      expect(DeviceKind.of(d), DeviceKind.iot);
    });

    test('HomeKit category sets the kind', () {
      expect(DeviceKind.of(device(services: ['_hap._tcp'], txt: {'ci': '17'})), DeviceKind.iot);
    });

    test('Linux box announcing _workstation', () {
      final r = recognize(device(ttl: 64, services: ['_workstation._tcp']));
      expect(
        r.os,
        isA<OperatingSystem>().having((o) => o.name, 'name', 'Linux').having((o) => o.isGuess, 'guess', true),
      );
    });

    test('the gateway IP still wins over pack kinds', () {
      final d = device(services: ['_hue._tcp']);
      expect(DeviceKind.of(d, gatewayIp: d.ip), DeviceKind.gateway);
    });

    test('open ports: printer, iPhone lockdown, RDP, Synology DSM, Linux SSH', () {
      expect(DeviceKind.of(device(openPorts: {9100})), DeviceKind.printer);

      final iphone = device(vendor: 'Private (randomized MAC)', openPorts: {62078});
      final ir = recognize(iphone);
      expect(ir.brand, const Fact('Apple', Confidence.likely));
      expect(ir.os?.name, 'iOS');
      expect(DeviceKind.of(iphone), DeviceKind.mobile);

      final win = recognize(device(openPorts: {3389}));
      expect(win.os?.name, 'Windows');
      expect(win.os?.isGuess, isTrue);

      final syn = device(openPorts: {5000}, services: ['_workstation._tcp']);
      final sr = recognize(syn);
      expect(sr.brand, const Fact('Synology', Confidence.likely));
      expect(sr.family, const Fact('DiskStation', Confidence.likely));
      expect(DeviceKind.of(syn), DeviceKind.nas);

      final linux = recognize(device(openPorts: {22}, ttl: 64));
      expect(linux.os?.name, 'Linux');
      expect(linux.os?.isGuess, isTrue);
    });

    test('HTTP title and Server header identify devices as known', () {
      final pve = device(
        openPorts: {8006, 32400},
        httpProbes: const [HttpProbe(port: 8006, status: 200, title: 'pve - Proxmox Virtual Environment')],
      );
      final pr = recognize(pve);
      expect(pr.brand, const Fact('Proxmox', Confidence.known));
      expect(pr.os?.name, 'Proxmox VE');
      expect(pr.os?.isGuess, isFalse);
      expect(DeviceKind.of(pve), DeviceKind.nas, reason: 'known HTTP kind beats likely port kind');

      final router = device(
        httpProbes: const [HttpProbe(port: 80, status: 200, title: 'RouterOS router configuration page')],
      );
      expect(recognize(router).brand, const Fact('MikroTik', Confidence.known));
      expect(recognize(router).os?.name, 'RouterOS');
      expect(DeviceKind.of(router), DeviceKind.network);

      final brother = device(
        httpProbes: const [HttpProbe(port: 80, status: 200, server: 'Debut/1.20')],
      );
      expect(recognize(brother).brand, const Fact('Brother', Confidence.known));
      expect(DeviceKind.of(brother), DeviceKind.printer);

      final iis = device(
        httpProbes: const [HttpProbe(port: 80, status: 200, server: 'Microsoft-IIS/10.0')],
      );
      expect(recognize(iis).os?.name, 'Windows');
      expect(recognize(iis).os?.isGuess, isFalse);
    });
  });

  test('the new signals do not change the fingerprint (learned labels stay)', () {
    final before = device(vendor: 'HP Inc.', model: 'OfficeJet', ttl: 64, services: ['_ipp._tcp']);
    final after = DiscoveredDevice(
      ip: before.ip,
      vendor: before.vendor,
      model: before.model,
      ttl: before.ttl,
      services: before.services,
      netbios: 'HP9AC242/WORKGROUP',
      txt: const {'ty': 'HP OfficeJet Pro 9010 series'},
      location: 'http://10.42.0.9:80/desc.xml',
      openPorts: const {80, 9100},
      httpProbes: const [HttpProbe(port: 80, status: 200, title: 'HP OfficeJet Pro', server: 'HP HTTP Server')],
    );
    expect(Fingerprint.of(after), Fingerprint.of(before));
  });

  test('merge keeps the new signals and unions TXT', () {
    final a = device(netbios: 'NAS/WORKGROUP', txt: {'md': 'A'});
    final b = DiscoveredDevice(ip: a.ip, txt: const {'osxvers': '23'}, location: 'http://10.42.0.9/d.xml');
    final m = a.merge(b);
    expect(m.netbios, 'NAS/WORKGROUP');
    expect(m.txt, {'md': 'A', 'osxvers': '23'});
    expect(m.location, 'http://10.42.0.9/d.xml');
  });

  group('summary, for lists', () {
    test('brand and model, without repeating the brand', () {
      const r = Recognition(brand: Fact('Google', Confidence.known), model: Fact('Nest Mini', Confidence.known));
      expect(r.summary, const Fact('Google Nest Mini', Confidence.known));
      const s = Recognition(brand: Fact('HP', Confidence.known), model: Fact('HP OfficeJet', Confidence.known));
      expect(s.summary?.value, 'HP OfficeJet');
    });

    test('a guessed brand makes the summary a guess', () {
      const r = Recognition(brand: Fact('Lenovo', Confidence.likely), family: Fact('ThinkPad', Confidence.known));
      expect(r.summary, const Fact('Lenovo ThinkPad', Confidence.likely));
    });

    test('the brand alone, or nothing', () {
      expect(
        const Recognition(brand: Fact('Apple', Confidence.likely)).summary,
        const Fact('Apple', Confidence.likely),
      );
      expect(const Recognition(module: Fact('Espressif', Confidence.known)).summary, isNull);
    });
  });
}
