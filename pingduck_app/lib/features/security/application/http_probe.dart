/// One small `GET /` against a device on the LAN, keeping only what the
/// network check needs. The parsing rules are shared with the agent through
/// test/fixtures/http_probe.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../domain/checks.dart' show cleanText;
import '../domain/probes.dart';

const _timeout = Duration(seconds: 2);
const _maxBody = 64 * 1024;

/// Ports that speak TLS from the first byte.
const _httpsPorts = {443, 5001, 8443};

/// Null when [ip] is outside [cidr] or nothing there answers HTTP.
///
/// Any certificate is accepted: this reads a banner, it doesn't trust it.
/// At most one redirect is followed, and only to the same address.
Future<HttpProbe?> httpProbe(String ip, int port, {required String cidr, Duration timeout = _timeout}) async {
  if (!inCidr(ip, cidr)) return null;
  final client = HttpClient()
    ..findProxy = ((_) => 'DIRECT')
    ..badCertificateCallback = ((_, _, _) => true)
    ..userAgent = 'PingDuck';
  try {
    var url = Uri(scheme: _httpsPorts.contains(port) ? 'https' : 'http', host: ip, port: port, path: '/');
    var page = await _get(client, url, timeout);
    var toLogin = false;
    final location = Uri.tryParse(page.location ?? '');
    if (page.location != null && location != null) {
      final next = url.resolveUri(location);
      toLogin = _isLoginUrl(next);
      if (next.host == ip && (next.isScheme('http') || next.isScheme('https'))) {
        try {
          page = await _get(client, next, timeout);
          url = next;
          final again = Uri.tryParse(page.location ?? '');
          if (again != null) toLogin = toLogin || _isLoginUrl(url.resolveUri(again));
        } on Exception {
          // The redirect itself is still an answer.
        }
      }
    }
    return parseHttpProbe(
      port: port,
      status: page.status,
      server: page.server,
      authHeader: page.authHeader,
      body: page.body,
      redirectedToLogin: toLogin,
      https: url.isScheme('https'),
    );
  } on Exception {
    return null;
  } finally {
    client.close(force: true);
  }
}

typedef _Page = ({int status, String? server, bool authHeader, String? location, String body});

Future<_Page> _get(HttpClient client, Uri url, Duration timeout) async {
  final request = await client.getUrl(url).timeout(timeout);
  request.followRedirects = false;
  final response = await request.close().timeout(timeout);
  final redirect = response.statusCode >= 300 && response.statusCode < 400;
  return (
    status: response.statusCode,
    server: response.headers['server']?.firstOrNull,
    authHeader: response.headers['www-authenticate'] != null,
    location: redirect ? response.headers['location']?.firstOrNull : null,
    body: await readCapped(response, _maxBody, timeout),
  );
}

/// At most [max] bytes of [body], or what arrived within [timeout]: streams
/// (cameras) never end.
Future<String> readCapped(Stream<List<int>> body, int max, Duration timeout) async {
  final bytes = BytesBuilder();
  final clock = Stopwatch()..start();
  try {
    await for (final chunk in body.timeout(timeout)) {
      bytes.add(chunk.length > max - bytes.length ? chunk.sublist(0, max - bytes.length) : chunk);
      if (bytes.length >= max || clock.elapsed > timeout) break;
    }
  } on Exception {
    // Keep what arrived.
  }
  return utf8.decode(bytes.takeBytes(), allowMalformed: true);
}

// None of these may run past the tag they start in, or a hostile page could
// make them quadratic.
final _title = RegExp(r'<title[^<>]*>([^<]*)</title>', caseSensitive: false);
final _passwordField = RegExp(r'''<input\b[^<>]*\btype\s*=\s*["']?password\b''', caseSensitive: false);

/// `<meta http-equiv="refresh" content="0; url=/login">` and
/// `location.href = '/login.html'`.
final _pageRedirect = RegExp(
  r'''(?:http-equiv\s*=\s*["']?refresh[^<>]{0,200}url\s*=|location(?:\.href)?\s*=|location\.(?:replace|assign)\()\s*["']?([^"'>\s)]+)''',
  caseSensitive: false,
);
final _loginPath = RegExp(r'log[-_]?[io]n|sign[-_]?in|/auth(?:[/?#.]|$)|/sso\b', caseSensitive: false);

bool _isLoginUrl(Uri url) => _loginPath.hasMatch('${url.path}?${url.query}#${url.fragment}');

/// The facts kept from a response.
HttpProbe parseHttpProbe({
  required int port,
  required int status,
  String? server,
  bool authHeader = false,
  String body = '',
  bool redirectedToLogin = false,
  bool https = false,
}) {
  final title = cleanText(_unescape(_title.firstMatch(body)?.group(1) ?? ''), 100);
  return HttpProbe(
    port: port,
    status: status,
    server: server == null ? null : cleanText(server, 100),
    authHeader: authHeader,
    title: title.isEmpty ? null : title,
    hasPasswordField: _passwordField.hasMatch(body),
    redirectedToLogin: redirectedToLogin || _pageRedirect.allMatches(body).any((m) => _loginPath.hasMatch(m.group(1)!)),
    https: https,
  );
}

String _unescape(String s) => s
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');

/// Whether the dotted [ip] is inside [cidr], e.g. "10.42.0.0/24". False for
/// names and anything malformed.
bool inCidr(String ip, String cidr) {
  final slash = cidr.indexOf('/');
  final bits = slash < 0 ? null : int.tryParse(cidr.substring(slash + 1));
  final address = _ipv4(ip);
  final network = slash < 0 ? null : _ipv4(cidr.substring(0, slash));
  if (bits == null || bits < 1 || bits > 32 || address == null || network == null) return false;
  final mask = (0xFFFFFFFF << (32 - bits)) & 0xFFFFFFFF;
  return address & mask == network & mask;
}

int? _ipv4(String s) {
  final parts = s.split('.');
  if (parts.length != 4) return null;
  var value = 0;
  for (final part in parts) {
    final n = RegExp(r'^\d{1,3}$').hasMatch(part) ? int.parse(part) : 256;
    if (n > 255) return null;
    value = (value << 8) | n;
  }
  return value;
}
