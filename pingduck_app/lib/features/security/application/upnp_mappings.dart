/// Reads the ports the router forwards, over UPnP. Read only: nothing here
/// adds or removes a mapping, and nothing is sent anywhere but the gateway.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/probes.dart';
import 'http_probe.dart' show readCapped;

/// Windows takes about 2 s to report a refused connection, which must not
/// look like a slow router.
const _timeout = Duration(seconds: 3);
const maxMappings = 128;
const _maxDescription = 256 * 1024;

/// UPnP error for "no entry at this index"; 714 is what some routers say
/// instead.
const _endOfList = {713, 714};

class UpnpResult {
  const UpnpResult({required this.enabled, this.mappings = const []});

  /// The router answered as a UPnP internet gateway.
  final bool enabled;
  final List<PortMapping> mappings;

  static const off = UpnpResult(enabled: false);
}

/// [location] is the gateway's UPnP description URL. Returns
/// [UpnpResult.off] when there is no gateway service to ask, and null when
/// there should be one but it couldn't be read, so earlier results stand.
///
/// Every URL must be http on [gatewayIp] itself, as in the core's anti-SSRF
/// rule: a device must not be able to point the phone at another host.
Future<UpnpResult?> readPortMappings({
  required String gatewayIp,
  String? location,
  Duration timeout = _timeout,
  bool Function()? cancelled,
}) async {
  final description = location == null ? null : Uri.tryParse(location);
  if (description == null || !_onGateway(description, gatewayIp)) return UpnpResult.off;
  final client = HttpClient()
    ..findProxy = ((_) => 'DIRECT')
    ..userAgent = 'PingDuck';
  try {
    final (status, xml) = await _send(client, description, timeout, max: _maxDescription);
    if (status != 200) return null;
    final services = wanServices(xml, description).where((s) => _onGateway(s.control, gatewayIp));
    if (services.isEmpty) return UpnpResult.off;

    final mappings = <String, PortMapping>{};
    var failed = false;
    for (final service in services) {
      for (var i = 0; mappings.length < maxMappings && i < maxMappings; i++) {
        if (cancelled?.call() ?? false) return null;
        final (status, reply) = await _send(client, service.control, timeout, service: service.type, index: i);
        final entry = status == 200 ? parseMapping(reply) : null;
        if (entry == null) {
          failed = failed || !_endOfList.contains(int.tryParse(_element(reply, 'errorCode') ?? ''));
          break;
        }
        mappings['${entry.protocol}:${entry.externalPort}'] = entry;
      }
    }
    if (failed && mappings.isEmpty) return null;
    return UpnpResult(enabled: true, mappings: mappings.values.toList());
  } on SocketException {
    return UpnpResult.off; // Nothing listens there any more: UPnP was turned off.
  } on Exception {
    return null;
  } finally {
    client.close(force: true);
  }
}

bool _onGateway(Uri url, String gatewayIp) => url.isScheme('http') && url.host == gatewayIp;

/// A GET, or with [service] the SOAP call for the mapping at [index].
Future<(int, String)> _send(
  HttpClient client,
  Uri url,
  Duration timeout, {
  String? service,
  int index = 0,
  int max = 64 * 1024,
}) async {
  final request = await (service == null ? client.getUrl(url) : client.postUrl(url)).timeout(timeout);
  request.followRedirects = false;
  if (service != null) {
    final body = utf8.encode('<?xml version="1.0"?>\r\n'
        '<s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" '
        's:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/"><s:Body>'
        '<u:GetGenericPortMappingEntry xmlns:u="$service">'
        '<NewPortMappingIndex>$index</NewPortMappingIndex>'
        '</u:GetGenericPortMappingEntry></s:Body></s:Envelope>\r\n');
    request.headers
      ..set('Content-Type', 'text/xml; charset="utf-8"', preserveHeaderCase: true)
      ..set('SOAPAction', '"$service#GetGenericPortMappingEntry"', preserveHeaderCase: true);
    // Many routers can't read a chunked body.
    request.contentLength = body.length;
    request.add(body);
  }
  final response = await request.close().timeout(timeout);
  return (response.statusCode, await readCapped(response, max, timeout));
}

/// The text of the first [tag] element, whatever its namespace prefix; null
/// when missing, "" when empty.
String? _element(String xml, String tag) {
  final m = RegExp('<(?:[\\w-]+:)?$tag(?:\\s[^>]*)?(?:/>|>(.*?)</(?:[\\w-]+:)?$tag\\s*>)', dotAll: true)
      .firstMatch(xml);
  return m == null ? null : _unescape((m.group(1) ?? '').trim());
}

String _unescape(String s) => s
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll('&amp;', '&');

/// The WAN connection services of a description, with their control URLs
/// resolved against URLBase or the description's own address.
Iterable<({String type, Uri control})> wanServices(String xml, Uri description) sync* {
  final base = Uri.tryParse(_element(xml, 'URLBase') ?? '');
  final root = base == null || base.host.isEmpty ? description : base;
  final blocks = RegExp(r'<(?:[\w-]+:)?service>(.*?)</(?:[\w-]+:)?service>', dotAll: true);
  for (final block in blocks.allMatches(xml)) {
    final service = block.group(1)!;
    final type = _element(service, 'serviceType') ?? '';
    final control = _element(service, 'controlURL') ?? '';
    // The type goes into a header and the request body, so only a plain URN.
    if (!RegExp(r'^urn:[\w.-]+:service:WAN(?:IP|PPP)Connection:\d+$').hasMatch(type) || control.isEmpty) continue;
    final Uri url;
    try {
      url = root.resolve(control);
    } on FormatException {
      continue;
    }
    yield (type: type, control: url);
  }
}

/// A GetGenericPortMappingEntry response, or null if it isn't one.
PortMapping? parseMapping(String xml) {
  final external = int.tryParse(_element(xml, 'NewExternalPort') ?? '');
  final internal = int.tryParse(_element(xml, 'NewInternalPort') ?? '');
  final client = _element(xml, 'NewInternalClient');
  final protocol = _element(xml, 'NewProtocol')?.toUpperCase();
  if (external == null || internal == null || client == null || (protocol != 'TCP' && protocol != 'UDP')) return null;
  return PortMapping(
    externalPort: external,
    protocol: protocol!,
    internalClient: client,
    internalPort: internal,
    description: _element(xml, 'NewPortMappingDescription') ?? '',
    enabled: _element(xml, 'NewEnabled') != '0',
    leaseDuration: int.tryParse(_element(xml, 'NewLeaseDuration') ?? '') ?? 0,
  );
}
