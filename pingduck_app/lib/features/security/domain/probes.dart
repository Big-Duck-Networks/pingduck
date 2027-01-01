/// What the network check reads from a device: its web pages and the router's
/// port mappings. Pure Dart, so DiscoveredDevice can hold them.
library;

import 'dart:convert';

/// The facts kept from one `GET /` on a device (application/http_probe.dart).
class HttpProbe {
  const HttpProbe({
    required this.port,
    required this.status,
    this.server,
    this.authHeader = false,
    this.title,
    this.hasPasswordField = false,
    this.redirectedToLogin = false,
    this.https = false,
  });

  final int port;
  final int status;

  /// The Server response header.
  final String? server;

  /// The page asked for a login with WWW-Authenticate.
  final bool authHeader;

  /// The page's `<title>`.
  final String? title;
  final bool hasPasswordField;

  /// The page sent us to a login page.
  final bool redirectedToLogin;

  /// The page we ended up on was encrypted.
  final bool https;

  Map<String, Object?> toJson() => {
        'port': port,
        'status': status,
        'server': ?server,
        'authHeader': authHeader,
        'title': ?title,
        'hasPasswordField': hasPasswordField,
        'redirectedToLogin': redirectedToLogin,
        'https': https,
      };

  static HttpProbe fromJson(Map<String, dynamic> json) => HttpProbe(
        port: json['port'] as int,
        status: json['status'] as int,
        server: json['server'] as String?,
        authHeader: json['authHeader'] == true,
        title: json['title'] as String?,
        hasPasswordField: json['hasPasswordField'] == true,
        redirectedToLogin: json['redirectedToLogin'] == true,
        https: json['https'] == true,
      );

  static String encodeList(List<HttpProbe> probes) => jsonEncode([for (final p in probes) p.toJson()]);

  /// Empty for null or unreadable text.
  static List<HttpProbe> decodeList(String? text) {
    if (text == null || text.isEmpty) return const [];
    try {
      return [for (final p in jsonDecode(text) as List) fromJson(p as Map<String, dynamic>)];
    } on Object {
      return const [];
    }
  }
}

/// One port the router forwards from the internet to a device.
class PortMapping {
  const PortMapping({
    required this.externalPort,
    required this.protocol,
    required this.internalClient,
    required this.internalPort,
    this.description = '',
    this.enabled = true,
    this.leaseDuration = 0,
  });

  final int externalPort;

  /// "TCP" or "UDP".
  final String protocol;
  final String internalClient;
  final int internalPort;
  final String description;
  final bool enabled;

  /// Seconds left; 0 means it stays until removed.
  final int leaseDuration;
}
