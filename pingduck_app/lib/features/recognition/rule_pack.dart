import 'dart:convert';

import '../scanner/domain/device_kind.dart';
import '../scanner/domain/discovered_device.dart';
import 'fingerprint.dart';
import 'recognition.dart';

/// PingDuck's own device recognition database: the patterns [Recognizer],
/// [VendorName] and [DeviceKind] match signals against, as data instead of
/// code (decision 11 in .claude/plans/phase-7-recognition-and-security.md).
///
/// A copy ships in `assets/recognition/rules.json`; newer packs can replace
/// it at run time. A pack only holds patterns: the order signals are weighed
/// in and the confidence ladder stay in Dart. Every pattern is matched
/// case-insensitively.
class RulePack {
  RulePack._({
    required this.version,
    required this.brand,
    required this.module,
    required this.family,
    required this.appleModels,
    required this.signals,
  });

  /// The pack format this build reads. A pack with another schema is refused.
  static const schema = 1;

  static const bundledAsset = 'assets/recognition/rules.json';

  /// Limits that keep a pack (bundled or downloaded) cheap to load and match.
  static const maxBytes = 512 * 1024;
  static const maxRules = 4000;
  static const maxPattern = 200;

  /// Signal fields a rule's `when` can name. `txt:<key>` reads one mDNS TXT
  /// key. `dhcp.*` is reserved for signals Milestone 5 collects, so packs can
  /// use them without a schema change; until then they never match.
  static const fields = {
    'vendor', 'hostname', 'model', 'server', 'service', 'netbios', 'ttl', //
    'port', 'http.title', 'http.server', 'dhcp.vendor', 'dhcp.params',
  };

  /// What a signal rule can set.
  static const outputs = {'brand', 'model', 'family', 'os', 'osVersion', 'kind'};

  final int version;

  /// Brands by MAC vendor or self-reported maker ("LCFC(Hefei)…" → Lenovo).
  final List<NameRule> brand;

  /// Wi-Fi module and contract makers: the OUI names the part, not the product.
  final List<NameRule> module;

  /// A product family by brand, from the start of the model name.
  final List<FamilyRule> family;

  /// Apple model identifiers ("MacBookPro") and the product they name.
  final Map<String, String> appleModels;

  /// General rules: signal patterns → brand, model, family, OS or kind.
  final List<SignalRule> signals;

  /// The pack in use: the bundled one, until a newer valid pack loads.
  static RulePack active = empty;

  /// No rules at all. Only used before the bundled pack loads.
  static final empty = RulePack._(
    version: 0,
    brand: const [],
    module: const [],
    family: const [],
    appleModels: const {},
    signals: const [],
  );

  /// Parses and validates a whole pack. Throws [FormatException] on anything
  /// wrong, so a bad pack is refused whole, never half applied.
  static RulePack parse(String source) {
    if (source.length > maxBytes) throw const FormatException('rule pack too large');
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException catch (e) {
      throw FormatException('rule pack is not JSON: ${e.message}');
    }
    final root = _map(json, 'pack');
    if (root['schema'] != schema) throw FormatException('rule pack schema ${root['schema']}, expected $schema');
    final version = root['version'];
    if (version is! int || version < 1) throw const FormatException('rule pack version must be a positive integer');
    final tables = _map(root['tables'], 'tables');
    const known = {'brand', 'module', 'family', 'appleModels', 'signals'};
    for (final k in tables.keys) {
      if (!known.contains(k)) throw FormatException('unknown table "$k"');
    }

    var count = 0;
    List<Map<String, Object?>> rows(String table) {
      final list = tables[table] ?? const [];
      if (list is! List) throw FormatException('table "$table" must be a list');
      count += list.length;
      if (count > maxRules) throw const FormatException('too many rules');
      return [for (final (i, r) in list.indexed) _map(r, '$table[$i]')];
    }

    final brand = [for (final r in rows('brand')) _nameRule(r)];
    final module = [for (final r in rows('module')) _nameRule(r)];
    final family = [
      for (final r in rows('family'))
        (brand: _string(r, 'brand'), pattern: _regex(_string(r, 'pattern')), family: _string(r, 'family')),
    ];
    final apple = _map(tables['appleModels'] ?? const <String, Object?>{}, 'appleModels');
    count += apple.length;
    if (count > maxRules) throw const FormatException('too many rules');
    final appleModels = {
      for (final e in apple.entries)
        e.key: e.value is String && (e.value as String).isNotEmpty
            ? e.value as String
            : throw FormatException('appleModels["${e.key}"] must be a name'),
    };
    final signals = [for (final (i, r) in rows('signals').indexed) SignalRule._parse(r, 'signals[$i]')];
    return RulePack._(
      version: version,
      brand: brand,
      module: module,
      family: family,
      appleModels: appleModels,
      signals: signals,
    );
  }

  /// The first [brand] rule matching [vendor], or null.
  String? brandOf(String vendor) => _firstName(brand, vendor);

  /// The first [module] rule matching [vendor], or null.
  String? moduleOf(String vendor) => _firstName(module, vendor);

  /// Every signal rule [d] matches, in pack order, with `$1`-style
  /// placeholders filled in. Outputs that came out empty are left out.
  List<SignalMatch> match(DiscoveredDevice d) {
    final out = <SignalMatch>[];
    for (final r in signals) {
      final m = r._match(d);
      if (m != null && m.set.isNotEmpty) out.add(m);
    }
    return out;
  }

  static String? _firstName(List<NameRule> rules, String text) {
    for (final r in rules) {
      if (r.pattern.hasMatch(text)) return r.name;
    }
    return null;
  }

  static NameRule _nameRule(Map<String, Object?> r) =>
      (name: _string(r, 'name'), pattern: _regex(_string(r, 'pattern')));

  static Map<String, Object?> _map(Object? v, String what) =>
      v is Map<String, Object?> ? v : throw FormatException('$what must be an object');

  static String _string(Map<String, Object?> r, String key) {
    final v = r[key];
    if (v is! String || v.isEmpty) throw FormatException('"$key" must be a non-empty string');
    return v;
  }

  static RegExp _regex(String pattern) {
    if (pattern.length > maxPattern) throw FormatException('pattern longer than $maxPattern: $pattern');
    try {
      return RegExp(pattern, caseSensitive: false);
    } on FormatException {
      throw FormatException('bad pattern: $pattern');
    }
  }
}

typedef NameRule = ({String name, RegExp pattern});
typedef FamilyRule = ({String brand, RegExp pattern, String family});

/// What one signal rule concluded about a device.
typedef SignalMatch = ({Map<String, String> set, Confidence confidence});

/// "When every listed signal matches, set these fields." `$0`-`$9` in an
/// output are the groups of the first `when` pattern.
class SignalRule {
  SignalRule._(this.when, this.set, this.confidence);

  final List<(String, RegExp)> when;
  final Map<String, String> set;
  final Confidence confidence;

  static SignalRule _parse(Map<String, Object?> r, String where) {
    for (final k in r.keys) {
      if (!const {'when', 'set', 'confidence', 'note'}.contains(k)) throw FormatException('$where: unknown key "$k"');
    }
    final when = RulePack._map(r['when'], '$where.when');
    if (when.isEmpty) throw FormatException('$where: "when" is empty');
    final conditions = <(String, RegExp)>[];
    for (final e in when.entries) {
      final field = e.key;
      final valid = RulePack.fields.contains(field) || (field.startsWith('txt:') && field.length > 4);
      if (!valid) throw FormatException('$where: unknown field "$field"');
      final p = e.value;
      if (p is! String || p.isEmpty) throw FormatException('$where: pattern for "$field" must be a string');
      conditions.add((field, RulePack._regex(p)));
    }
    final set = RulePack._map(r['set'], '$where.set');
    if (set.isEmpty) throw FormatException('$where: "set" is empty');
    final outputs = <String, String>{};
    for (final e in set.entries) {
      if (!RulePack.outputs.contains(e.key)) throw FormatException('$where: cannot set "${e.key}"');
      final v = e.value;
      if (v is! String || v.isEmpty) throw FormatException('$where: "${e.key}" must be a non-empty string');
      if (e.key == 'kind' && !DeviceKind.values.any((k) => k.name == v)) {
        throw FormatException('$where: unknown kind "$v"');
      }
      outputs[e.key] = v;
    }
    final confidence = switch (r['confidence']) {
      'known' => Confidence.known,
      'likely' => Confidence.likely,
      _ => throw FormatException('$where: confidence must be "known" or "likely"'),
    };
    return SignalRule._(conditions, outputs, confidence);
  }

  static final _placeholder = RegExp(r'\$(\d)');

  SignalMatch? _match(DiscoveredDevice d) {
    RegExpMatch? first;
    for (final (field, pattern) in when) {
      RegExpMatch? hit;
      for (final value in _values(d, field)) {
        hit = pattern.firstMatch(value);
        if (hit != null) break;
      }
      if (hit == null) return null;
      first ??= hit;
    }
    final out = <String, String>{};
    for (final e in set.entries) {
      final v = e.value.replaceAllMapped(_placeholder, (m) {
        final g = int.parse(m[1]!);
        return g <= first!.groupCount ? first[g] ?? '' : '';
      }).trim();
      if (v.isNotEmpty) out[e.key] = v;
    }
    return (set: out, confidence: confidence);
  }

  /// The values of [field] on [d]. Services, open ports and HTTP probes can be
  /// several; the rest one.
  static Iterable<String> _values(DiscoveredDevice d, String field) {
    String? one;
    switch (field) {
      case 'vendor':
        one = d.hasPrivateMac ? null : d.vendor;
      case 'hostname':
        one = d.hostname;
      case 'model':
        one = d.model;
      case 'server':
        one = d.server;
      case 'service':
        return d.services;
      case 'netbios':
        one = d.netbios;
      case 'ttl':
        one = Fingerprint.initialTtl(d.ttl)?.toString();
      case 'port':
        return [for (final p in d.openPorts) '$p'];
      case 'http.title':
        return [
          for (final p in d.httpProbes)
            if (p.title != null && p.title!.isNotEmpty) p.title!,
        ];
      case 'http.server':
        return [
          for (final p in d.httpProbes)
            if (p.server != null && p.server!.isNotEmpty) p.server!,
        ];
      default:
        if (field.startsWith('txt:')) one = d.txt[field.substring(4)];
    }
    return one == null || one.isEmpty ? const [] : [one];
  }
}
