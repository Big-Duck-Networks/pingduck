/// The network check: turns what a sweep collected into findings a home user
/// can act on. Pure, no I/O.
library;

import '../../recognition/recognition.dart';
import '../../scanner/domain/device_kind.dart';
import '../../scanner/domain/discovered_device.dart';
import 'port_catalog.dart';
import 'probes.dart';

export 'port_catalog.dart' show Severity;

class Finding {
  const Finding({
    required this.key,
    required this.severity,
    required this.title,
    required this.why,
    required this.fix,
    required this.facts,
    this.deviceId,
    this.port,
  });

  /// Stable across checks, for dismissals: `port:<mac-or-ip>:3389`.
  final String key;
  final Severity severity;
  final String title;
  final String why;
  final String fix;

  /// What the finding rests on. A dismissed finding comes back when this
  /// changes.
  final String facts;

  /// [DiscoveredDevice.id] of the device it is about, when known.
  final String? deviceId;
  final int? port;
}

/// A device as the checks see it.
class SnapshotDevice {
  const SnapshotDevice(this.device, {required this.kind, this.recognition = const Recognition(), this.checked = true});

  final DiscoveredDevice device;
  final DeviceKind kind;
  final Recognition recognition;

  /// False when the latest check did not reach the device; its stored ports
  /// are then too old to report, but it still names port mappings.
  final bool checked;
}

class NetworkSnapshot {
  const NetworkSnapshot({
    this.devices = const [],
    this.mappings = const [],
    this.gatewayIp,
    this.upnpEnabled = false,
  });

  final List<SnapshotDevice> devices;
  final List<PortMapping> mappings;
  final String? gatewayIp;

  /// The router answered as a UPnP internet gateway.
  final bool upnpEnabled;
}

/// Ports that are dangerous to open to the internet.
const _riskyMappedPorts = {22, 23, 445, 3389, 5900, ...databasePorts};

/// What a risky port is, in words a home user knows.
String _plainName(int port) => switch (port) {
      22 => 'Remote login (SSH)',
      23 => 'Telnet',
      445 => 'File sharing',
      3389 => 'Remote Desktop',
      5900 => 'Screen sharing',
      _ => '${portInfo(port).service} database',
    };

/// Worst first.
List<Finding> evaluate(NetworkSnapshot snapshot) {
  final findings = <Finding>[
    for (final d in snapshot.devices)
      if (d.checked) ..._deviceFindings(d, snapshot.gatewayIp),
    ..._mappingFindings(snapshot),
    if (snapshot.upnpEnabled) _upnpEnabled,
  ];
  findings.sort((a, b) {
    final bySeverity = a.severity.index.compareTo(b.severity.index);
    return bySeverity != 0 ? bySeverity : a.title.compareTo(b.title);
  });
  return findings;
}

/// Splits [findings] by what the user marked as expected ([dismissed] is
/// finding key to the facts at that time).
({List<Finding> active, List<Finding> expected}) splitDismissed(
  List<Finding> findings,
  Map<String, String> dismissed,
) {
  final active = <Finding>[], expected = <Finding>[];
  for (final f in findings) {
    (dismissed[f.key] == f.facts ? expected : active).add(f);
  }
  return (active: active, expected: expected);
}

const _upnpEnabled = Finding(
  key: 'upnp-enabled',
  severity: Severity.info,
  title: 'UPnP is on at your router',
  why: 'UPnP lets apps and devices on your network open ports to the internet without asking you.',
  fix: "If nothing you use needs it, turn UPnP off in the router's settings. "
      'Game consoles and some apps may stop accepting connections.',
  facts: 'on',
);

Iterable<Finding> _deviceFindings(SnapshotDevice s, String? gatewayIp) sync* {
  final d = s.device;
  final ports = d.openPorts;
  if (ports.isEmpty) return;
  final isRouter = d.ip == gatewayIp;
  final name = isRouter ? 'your router' : d.displayName;

  Finding port(int p, Severity severity, {required String title, required String why, String? fix}) => Finding(
        key: 'port:${d.id}:$p',
        severity: severity,
        title: title,
        why: why,
        fix: fix ?? portInfo(p).fix!,
        facts: '${severity.name}:$p',
        deviceId: d.id,
        port: p,
      );

  if (ports.contains(23)) {
    yield isRouter
        ? port(23, Severity.high,
            title: 'Telnet is open on your router',
            why: 'Anyone on your network can try to log in to the router, and Telnet sends the password '
                'unencrypted.',
            fix: "Turn Telnet off in the router's settings. If there is no setting, update the router's firmware.")
        : port(23, Severity.high,
            title: 'Telnet is open on $name',
            why: 'Telnet lets someone control the device and sends the password unencrypted, so others on your '
                'network can read it.');
  }
  if (isRouter && ports.contains(22)) {
    yield port(22, Severity.medium,
        title: 'Remote login (SSH) is open on your router',
        why: "Anyone on your network can try to log in to the router's command line.",
        fix: "If you don't use it, turn SSH off in the router's settings. If you do, use a long password or a key.");
  }
  if (isRouter && ports.contains(7547)) {
    yield port(7547, Severity.medium,
        title: "Your router's remote management port is open",
        why: 'Port 7547 lets an internet provider manage the router. It has had serious security holes.');
  }

  for (final p in databasePorts.where(ports.contains)) {
    final asksForLogin = d.httpProbes.any((h) => h.port == p && (h.authHeader || h.status == 401));
    yield port(p, asksForLogin ? Severity.medium : Severity.high,
        title: '${portInfo(p).service} database is open on $name',
        why: asksForLogin
            ? 'Other devices on your network can reach this database. It asks for a login.'
            : 'Other devices on your network can reach this database, and we saw no sign that it asks for a '
                'password.');
  }

  if (ports.contains(3389)) {
    yield port(3389, Severity.medium,
        title: 'Remote Desktop is open on $name',
        why: 'Anyone on your network can try to sign in and control this computer.');
  }
  if (ports.contains(5900)) {
    yield port(5900, Severity.medium,
        title: 'Screen sharing (VNC) is open on $name',
        why: 'Anyone on your network can try to see and control this screen.');
  }
  if (ports.contains(21)) {
    yield port(21, Severity.medium,
        title: 'File transfer (FTP) is open on $name',
        why: 'FTP sends passwords and files unencrypted, so others on your network can read them.');
  }
  if (ports.contains(1883)) {
    yield port(1883, Severity.medium,
        title: 'Smart home messages are not encrypted on $name',
        why: 'It runs an MQTT server, which passes messages between smart home devices. On this port they are not '
            'encrypted, and many setups ask for no password.');
  }
  if (ports.contains(445) && !_sharesFilesByDesign(s)) {
    yield port(445, Severity.medium,
        title: 'File sharing is open on $name',
        why: "This doesn't look like a computer or a NAS, but it offers files to your network.");
  }
  if (ports.contains(554)) {
    yield port(554, Severity.info,
        title: 'Video stream on $name',
        why: 'It offers a camera stream (RTSP). Some cameras show it to anyone on the network.');
  }

  final open = _openWebPages(s, isRouter);
  if (open.isNotEmpty) {
    final first = open.first;
    final address = '${first.https ? 'https' : 'http'}://${d.ip}:${first.port}';
    yield Finding(
      key: 'web:${d.id}',
      severity: Severity.medium,
      title: isRouter ? "Your router's web page shows no login" : "$name's web page shows no login",
      why: 'We opened its web page and saw no sign-in. Anyone on your network may be able to change its '
          'settings. Some pages only ask for a password later, so check.',
      fix: 'Open $address in a browser. If you can change settings without signing in, set an admin '
          "password in the device's settings.",
      facts: [for (final h in open) h.port].join(','),
      deviceId: d.id,
      port: first.port,
    );
  }

  if (isRouter && _adminOnlyOverHttp(d)) {
    yield Finding(
      key: 'router-http:${d.id}',
      severity: Severity.info,
      title: "Your router's admin page is not encrypted",
      why: 'The router only offers its settings page over plain HTTP, so others on your network could read '
          'the admin password when you sign in.',
      fix: "If the router's settings have an option for HTTPS access, turn it on.",
      facts: 'http',
      deviceId: d.id,
    );
  }
}

/// A computer or NAS: SMB there is what it is for.
bool _sharesFilesByDesign(SnapshotDevice s) =>
    const {DeviceKind.nas, DeviceKind.workstation, DeviceKind.virtual}.contains(s.kind) ||
    const {'Windows', 'macOS'}.contains(s.recognition.os?.name) ||
    s.device.openPorts.contains(135); // Windows

bool _isCamera(SnapshotDevice s) {
  final words = [s.recognition.family?.value, s.recognition.model?.value].whereType<String>().join(' ');
  return s.device.openPorts.contains(554) || words.toLowerCase().contains('camera');
}

final _loginTitle = RegExp(r'log[ -]?[io]n|sign[ -]?in', caseSensitive: false);

/// Web pages on an IoT device, camera, printer or router that open without
/// asking who you are.
List<HttpProbe> _openWebPages(SnapshotDevice s, bool isRouter) {
  final applies = isRouter ||
      const {DeviceKind.iot, DeviceKind.printer, DeviceKind.gateway, DeviceKind.network}.contains(s.kind) ||
      _isCamera(s);
  if (!applies) return const [];
  return [
    for (final h in s.device.httpProbes)
      if (webPorts.contains(h.port) &&
          h.status == 200 &&
          !h.authHeader &&
          !h.hasPasswordField &&
          !h.redirectedToLogin &&
          !_loginTitle.hasMatch(h.title ?? ''))
        h,
  ]..sort((a, b) => a.port.compareTo(b.port));
}

bool _adminOnlyOverHttp(DiscoveredDevice d) {
  final pages = d.httpProbes.where((h) => webPorts.contains(h.port));
  return pages.isNotEmpty &&
      pages.every((h) => !h.https) &&
      !d.openPorts.contains(443) &&
      !d.openPorts.contains(8443);
}

Iterable<Finding> _mappingFindings(NetworkSnapshot snapshot) sync* {
  final byIp = {for (final s in snapshot.devices) s.device.ip: s.device};
  for (final m in snapshot.mappings) {
    if (!m.enabled) continue;
    final target = byIp[m.internalClient];
    final name =
        m.internalClient == snapshot.gatewayIp ? 'your router' : target?.displayName ?? cleanText(m.internalClient);
    final risky = [m.internalPort, m.externalPort].where(_riskyMappedPorts.contains).firstOrNull;
    final label = cleanText(m.description);
    final forward = 'Your router sends internet port ${m.externalPort} (${m.protocol}) to port '
        '${m.internalPort} on $name${label.isEmpty ? '' : ', listed as "$label"'}.';
    yield Finding(
      key: 'upnp:${m.protocol}:${m.externalPort}',
      severity: risky == null ? Severity.medium : Severity.high,
      title: risky == null
          ? '$name has a port open to the internet'
          : '${_plainName(risky)} on $name is open to the internet',
      why: risky == null ? forward : '$forward Anyone on the internet can try to get in.',
      fix: "Delete this entry in the router's settings (look under UPnP or port forwarding). Then turn off "
          'the feature on $name that asked for it, or turn UPnP off on the router.',
      facts: '${m.internalClient}:${m.internalPort}',
      deviceId: target?.id,
      port: m.externalPort,
    );
  }
}

/// Text a device or router sent, made safe to show: no control characters,
/// one line, short.
String cleanText(String text, [int max = 60]) {
  final line = text.replaceAll(RegExp(r'[\x00-\x1F\x7F]+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  return line.length <= max ? line : '${line.substring(0, max)}…';
}
