/// Every TCP port PingDuck knows by name, and the lists it scans. Pure Dart.
library;

/// How much a finding, or an open port, matters.
enum Severity { high, medium, info }

/// A well-known port with what it usually is and whether exposing it on a LAN
/// deserves a second look.
class PortInfo {
  const PortInfo(this.port, this.service, {this.risk, this.severity, this.fix});

  final int port;
  final String service;

  /// Why an open port is worth attention, or null when it is routine.
  final String? risk;

  /// How much that matters; null when [risk] is.
  final Severity? severity;

  /// What a home user can do about it, or null when there is nothing to do.
  final String? fix;
}

const _databaseFix = 'Let the database accept connections only from the machine that uses it, '
    'and make sure it asks for a password.';

const portCatalog = <PortInfo>[
  PortInfo(20, 'FTP-Data', risk: 'Plaintext data channel', severity: Severity.info),
  PortInfo(21, 'FTP',
      risk: 'Plaintext logins',
      severity: Severity.medium,
      fix: 'Turn FTP off. Use SFTP or file sharing with a password instead.'),
  PortInfo(22, 'SSH'),
  PortInfo(23, 'Telnet',
      risk: 'Plaintext remote shell',
      severity: Severity.high,
      fix: "Turn Telnet off in the device's settings and use SSH if you need remote access. "
          'If there is no setting, update its firmware or keep it off your main network.'),
  PortInfo(25, 'SMTP', risk: 'Mail server; check authentication', severity: Severity.info),
  PortInfo(53, 'DNS'),
  PortInfo(67, 'DHCP Server'),
  PortInfo(68, 'DHCP Client'),
  PortInfo(80, 'HTTP'),
  PortInfo(81, 'HTTP-alt'),
  PortInfo(110, 'POP3', risk: 'Plaintext mail retrieval', severity: Severity.info),
  PortInfo(123, 'NTP'),
  PortInfo(135, 'RPC Endpoint', risk: 'Windows RPC; often targeted by exploits', severity: Severity.info),
  PortInfo(139, 'NetBIOS', risk: 'Legacy file sharing', severity: Severity.info),
  PortInfo(143, 'IMAP', risk: 'Plaintext mail access', severity: Severity.info),
  PortInfo(161, 'SNMP', risk: 'Check for default public community strings', severity: Severity.info),
  PortInfo(443, 'HTTPS'),
  PortInfo(445, 'SMB',
      risk: 'File sharing; keep off untrusted networks',
      severity: Severity.medium,
      fix: "Turn off file sharing in the device's settings if you don't use it."),
  PortInfo(465, 'SMTPS'),
  PortInfo(515, 'LPD print'),
  PortInfo(548, 'AFP'),
  PortInfo(554, 'RTSP',
      risk: 'Camera streams are often unauthenticated',
      severity: Severity.info,
      fix: "Check in the camera's settings that the video stream asks for a password."),
  PortInfo(587, 'Submission (SMTP)'),
  PortInfo(631, 'IPP'),
  PortInfo(993, 'IMAPS'),
  PortInfo(995, 'POP3S'),
  PortInfo(1194, 'OpenVPN'),
  PortInfo(1433, 'MS-SQL', risk: 'Database server exposed', severity: Severity.medium, fix: _databaseFix),
  PortInfo(1521, 'Oracle DB', risk: 'Database server exposed', severity: Severity.medium, fix: _databaseFix),
  PortInfo(1883, 'MQTT',
      risk: 'Often unauthenticated',
      severity: Severity.medium,
      fix: 'Set a username and password on the MQTT broker, or turn on its encrypted port (8883) '
          'and turn this one off.'),
  PortInfo(2049, 'NFS', risk: 'Network filesystem; ensure host access controls', severity: Severity.info),
  PortInfo(3000, 'Node/Dev Web'),
  PortInfo(3306, 'MySQL', risk: 'Database server exposed', severity: Severity.medium, fix: _databaseFix),
  PortInfo(3389, 'RDP',
      risk: 'Remote desktop; a common attack target',
      severity: Severity.medium,
      fix: "Turn Remote Desktop off if you don't use it. If you do, give every account a strong password."),
  PortInfo(5000, 'UPnP / DSM'),
  PortInfo(5001, 'DSM HTTPS'),
  PortInfo(5432, 'PostgreSQL', risk: 'Database server exposed', severity: Severity.medium, fix: _databaseFix),
  PortInfo(5672, 'RabbitMQ'),
  PortInfo(5900, 'VNC',
      risk: 'Remote desktop; often weakly protected',
      severity: Severity.medium,
      fix: "Turn screen sharing off if you don't use it. If you do, give it a strong password."),
  PortInfo(6379, 'Redis', risk: 'Often unauthenticated by default', severity: Severity.medium, fix: _databaseFix),
  PortInfo(7547, 'TR-069',
      risk: 'Remote management port used by internet providers',
      severity: Severity.medium,
      fix: "Update the router's firmware. If your internet provider doesn't manage the router, "
          'turn off remote management (TR-069 or CWMP) in its settings.'),
  PortInfo(8000, 'HTTP-Dev'),
  PortInfo(8008, 'Cast'),
  PortInfo(8080, 'HTTP-alt'),
  PortInfo(8081, 'HTTP-alt'),
  PortInfo(8123, 'Home Assistant'),
  PortInfo(8443, 'HTTPS-alt'),
  PortInfo(8883, 'MQTT TLS'),
  PortInfo(8888, 'Jupyter/Admin'),
  PortInfo(9000, 'SonarQube / Portainer'),
  PortInfo(9100, 'Raw print'),
  PortInfo(9200, 'Elasticsearch',
      risk: 'Ensure cluster authentication is active', severity: Severity.medium, fix: _databaseFix),
  PortInfo(27017, 'MongoDB', risk: 'Database server exposed; check auth', severity: Severity.medium, fix: _databaseFix),
  PortInfo(32400, 'Plex'),
  PortInfo(62078, 'iPhone sync'),
];

final _byPort = {for (final p in portCatalog) p.port: p};

/// Name and risk of [port]; "TCP" without a risk for ports not in the catalog.
PortInfo portInfo(int port) => _byPort[port] ?? PortInfo(port, 'TCP');

/// The quick scan of Node Inspect and the Port Scanner.
const quickScanPorts = [21, 22, 23, 53, 80, 139, 443, 445, 554, 631, 1883, 3389, 5000, 5900, 8008, 8080, 8443, 9100];

/// What the network check probes on every device.
const securityPorts = [
  21, 22, 23, 25, 53, 80, 81, 110, 135, 139, 443, 445, 515, 548, 554, 631, 1433, 1883, 2049, 3306, 3389, //
  5000, 5001, 5432, 5900, 6379, 7547, 8000, 8080, 8081, 8123, 8443, 8883, 9000, 9100, 9200, 27017, 32400, 62078,
];

/// Ports that get an HTTP probe when open.
const webPorts = [80, 81, 443, 5000, 5001, 8000, 8080, 8081, 8443, 9000];

/// Database servers the checks know by name.
const databasePorts = [1433, 3306, 5432, 6379, 9200, 27017];
