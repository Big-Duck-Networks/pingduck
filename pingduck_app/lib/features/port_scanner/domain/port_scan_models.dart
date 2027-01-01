import 'dart:convert';
import '../../security/domain/port_catalog.dart';

/// Preset or custom port ranges for scanning.
enum PortScanProfile {
  quick('Quick (18)', 'Common critical services (HTTP, SSH, SMB, RTSP, RDP)'),
  standard('Standard (100)', 'Most frequent services and server daemon ports'),
  deep('Deep (1–1024)', 'Full reserved and well-known port range'),
  custom('Custom', 'User-specified comma-separated list of ports');

  const PortScanProfile(this.label, this.description);
  final String label;
  final String description;
}

/// Standard top 100 well-known and service ports.
const standardTop100Ports = [
  20, 21, 22, 23, 25, 53, 67, 68, 69, 80,
  110, 111, 119, 123, 135, 137, 138, 139, 143, 161,
  162, 179, 194, 389, 443, 445, 465, 500, 514, 515,
  520, 554, 587, 631, 636, 873, 902, 989, 990, 993,
  995, 1025, 1080, 1194, 1433, 1434, 1521, 1701, 1723, 1883,
  1900, 2049, 2082, 2083, 2086, 2087, 2181, 2222, 3000, 3128,
  3306, 3389, 4443, 5000, 5060, 5222, 5353, 5432, 5672, 5900,
  5985, 5986, 6379, 6667, 7000, 7001, 8000, 8008, 8080, 8081,
  8088, 8123, 8443, 8888, 9000, 9090, 9092, 9100, 9200, 9418,
  9999, 10000, 27017, 27018, 50000, 50070
];

/// Returns metadata and risk annotations for [port].
PortInfo lookupPortDetails(int port) => portInfo(port);

/// Normalizes and cleans raw host input (stripping protocol, trailing paths, or ports).
String cleanHostInput(String raw) {
  var s = raw.trim();
  if (s.isEmpty) return '';

  // Strip protocol
  if (s.toLowerCase().startsWith('http://')) {
    s = s.substring(7);
  } else if (s.toLowerCase().startsWith('https://')) {
    s = s.substring(8);
  }

  // Strip path or query
  final slash = s.indexOf('/');
  if (slash != -1) s = s.substring(0, slash);

  // Strip port if formatted as host:port (avoid stripping IPv6 if bracketed)
  if (!s.contains(']') && s.contains(':')) {
    final colon = s.indexOf(':');
    s = s.substring(0, colon);
  }

  return s.trim().toLowerCase();
}

/// A target host previously scanned, persisted in local storage.
class RecentPortScanHost {
  const RecentPortScanHost({
    required this.host,
    this.resolvedIp,
    required this.timestamp,
    required this.openPortsCount,
    required this.scannedPortsCount,
    this.profile = PortScanProfile.quick,
  });

  final String host;
  final String? resolvedIp;
  final DateTime timestamp;
  final int openPortsCount;
  final int scannedPortsCount;
  final PortScanProfile profile;

  Map<String, dynamic> toJson() => {
        'host': host,
        'resolvedIp': resolvedIp,
        'timestamp': timestamp.toIso8601String(),
        'openPortsCount': openPortsCount,
        'scannedPortsCount': scannedPortsCount,
        'profile': profile.name,
      };

  factory RecentPortScanHost.fromJson(Map<String, dynamic> json) {
    return RecentPortScanHost(
      host: json['host'] as String? ?? '',
      resolvedIp: json['resolvedIp'] as String?,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      openPortsCount: json['openPortsCount'] as int? ?? 0,
      scannedPortsCount: json['scannedPortsCount'] as int? ?? 0,
      profile: PortScanProfile.values.firstWhere(
        (p) => p.name == json['profile'],
        orElse: () => PortScanProfile.quick,
      ),
    );
  }

  static List<RecentPortScanHost> decodeList(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return const [];
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(RecentPortScanHost.fromJson)
            .where((h) => h.host.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  static String encodeList(List<RecentPortScanHost> list) =>
      jsonEncode(list.map((h) => h.toJson()).toList());
}
