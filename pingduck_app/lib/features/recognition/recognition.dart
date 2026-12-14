import '../scanner/domain/device_kind.dart';
import '../scanner/domain/discovered_device.dart';
import 'rule_pack.dart';
import 'vendor_name.dart';

/// [user]: the user said so (Node Inspect's Edit).
/// [known]: the device said so itself (mDNS, UPnP, its SSDP server string,
/// a rule-pack rule on something only it would say).
/// [community]: what most users who named a device with this fingerprint said
/// (shared_recognition.dart).
/// [likely]: inferred from indirect signals (MAC vendor, hostname, TTL), or
/// learned from a label the user gave a device that looks the same.
enum Confidence { user, known, community, likely }

class Fact {
  const Fact(this.value, this.confidence);
  final String value;
  final Confidence confidence;

  bool get isGuess => confidence == Confidence.likely;
  bool get isUser => confidence == Confidence.user;
  bool get isCommunity => confidence == Confidence.community;

  @override
  bool operator ==(Object other) => other is Fact && other.value == value && other.confidence == confidence;

  @override
  int get hashCode => Object.hash(value, confidence);

  @override
  String toString() => '$value${isGuess ? ' (likely)' : isCommunity ? ' (community)' : ''}';
}

class OperatingSystem {
  const OperatingSystem(this.name, {this.vendor, this.version, required this.confidence});
  final String name;
  final String? vendor;
  final String? version;
  final Confidence confidence;

  bool get isGuess => confidence == Confidence.likely;
  bool get isUser => confidence == Confidence.user;
  bool get isCommunity => confidence == Confidence.community;

  @override
  String toString() =>
      '$name${version == null ? '' : ' $version'}${isGuess ? ' (likely)' : isCommunity ? ' (community)' : ''}';
}

/// What a device is, as far as its own signals tell. Fields without a
/// signal behind them are null, never filled in.
class Recognition {
  const Recognition({this.brand, this.model, this.family, this.module, this.os});
  final Fact? brand;
  final Fact? model;
  final Fact? family;

  /// Maker of the network module when the MAC names the part, not the product.
  final Fact? module;
  final OperatingSystem? os;

  bool get hasDevice => brand != null || model != null || family != null || module != null;

  /// What the device is, in a few words, for lists and the topology:
  /// "Google Nest Mini", else the family ("ThinkPad"), else the brand. Only as
  /// sure as its least sure part. Null without a brand, model or family.
  Fact? get summary {
    final b = brand, m = model, f = family;
    final named = m ?? f;
    if (named == null) return b;
    final text = b == null || named.value.toLowerCase().startsWith(b.value.toLowerCase())
        ? named.value
        : '${b.value} ${named.value}';
    return Fact(text, _weakest([named, b]));
  }

  /// Any guess makes the whole a guess; else anything other users said; else
  /// anything the device said.
  static Confidence _weakest(List<Fact?> facts) {
    final c = [for (final f in facts) if (f != null) f.confidence];
    for (final weak in const [Confidence.likely, Confidence.community, Confidence.known]) {
      if (c.contains(weak)) return weak;
    }
    return Confidence.user;
  }

  /// Whether anything shown comes from neither the user nor the device, so
  /// there is something for the user to confirm.
  bool get canConfirm {
    bool open(Confidence? c) => c == Confidence.likely || c == Confidence.community;
    return open(brand?.confidence) ||
        open(model?.confidence) ||
        open(family?.confidence) ||
        open(module?.confidence) ||
        open(os?.confidence);
  }
}

/// Turns the signals a scan collected into Brand, Model, Family and OS.
/// Pure and cheap, so it runs whenever a device is shown.
abstract final class Recognizer {
  /// Per field, the user's own label wins, then what the device said itself,
  /// then [learned] (the user's label for a device with the same fingerprint),
  /// then [community] (other users' label for it), then the guesses from
  /// indirect signals.
  static Recognition of(DiscoveredDevice d, DeviceKind kind, {DeviceLabel? learned, DeviceLabel? community}) {
    final auto = _auto(d, kind);
    final mine = d.label;
    if ((mine?.isEmpty ?? true) && (learned?.isEmpty ?? true) && (community?.isEmpty ?? true)) return auto;

    Fact? pick(String? own, Fact? guess, String? taught, String? shared) {
      if (own != null) return Fact(own, Confidence.user);
      if (guess != null && !guess.isGuess) return guess;
      if (taught != null) return Fact(taught, Confidence.likely);
      if (shared != null) return Fact(shared, Confidence.community);
      return guess;
    }

    final brand = pick(mine?.brand, auto.brand, learned?.brand, community?.brand);
    final model = pick(mine?.model, auto.model, learned?.model, community?.model);
    var family = auto.family;
    if (model != auto.model && model != null) {
      final f = _family(brand?.value, _withoutBrand(model.value, brand?.value));
      family = f == null ? null : Fact(f, model.confidence);
    }

    var os = auto.os;
    if (mine?.os != null) {
      os = _labelOs(mine!.os!, Confidence.user);
    } else if (os == null || os.isGuess) {
      if (learned?.os != null) {
        os = _labelOs(learned!.os!, Confidence.likely);
      } else if (community?.os != null) {
        os = _labelOs(community!.os!, Confidence.community);
      }
    }
    return Recognition(brand: brand, model: model, family: family, module: auto.module, os: os);
  }

  /// "windows 11" → Windows, version 11, by Microsoft.
  static OperatingSystem _labelOs(String text, Confidence confidence) {
    final m = RegExp(r'^(.*?)\s+v?(\d[\w.]*)$').firstMatch(text.trim());
    final typed = m?.group(1) ?? text.trim();
    final name = _osNames.firstWhere((n) => n.toLowerCase() == typed.toLowerCase(), orElse: () => typed);
    return OperatingSystem(name, vendor: _osVendor[name], version: m?.group(2), confidence: confidence);
  }

  static final _osNames = [..._osVendor.keys, 'Linux'];

  static Recognition _auto(DiscoveredDevice d, DeviceKind kind) {
    final host = (d.hostname ?? '').toLowerCase();
    final rules = _Signals(RulePack.active.match(d));
    // The device named its model itself (mDNS, UPnP), so its MAC vendor is
    // the brand it ships under, not a guess.
    final selfDescribed = (d.model != null && !_isServerBanner(d.model!) &&
            d.sources.any((s) => s == DiscoverySource.mdns || s == DiscoverySource.ssdp)) ||
        rules.fact('model')?.confidence == Confidence.known;

    final appleModel = _appleModel(d.model) ?? _appleModel(d.txt['rpMd']) ?? _appleModel(d.txt['am']);
    final vendor = d.hasPrivateMac ? null : d.vendor;
    final module = vendor == null ? null : VendorName.module(vendor);

    final brand = _best([
      if (appleModel != null) const Fact('Apple', Confidence.known),
      if (vendor != null && module == null)
        Fact(VendorName.brand(vendor) ?? VendorName.tidy(vendor), selfDescribed ? Confidence.known : Confidence.likely),
      rules.fact('brand'),
      _brandFromHostname(host),
    ]);

    final ruleModel = rules.fact('model');
    final model = _best([
      if (appleModel != null) Fact(appleModel, Confidence.known),
      if (d.model != null && !_isServerBanner(d.model!)) Fact(_withoutBrand(d.model!, brand?.value), Confidence.known),
      if (ruleModel != null) Fact(_withoutBrand(ruleModel.value, brand?.value), ruleModel.confidence),
    ]);

    final family = _family(brand?.value, model?.value ?? host);
    return Recognition(
      brand: brand,
      model: model,
      family: family != null ? Fact(family, model?.confidence ?? Confidence.likely) : rules.fact('family'),
      module: module == null ? null : Fact(module, Confidence.known),
      os: _os(d, kind, brand?.value, family, host, rules),
    );
  }

  /// The first fact the device stated itself, else the first guess.
  static Fact? _best(List<Fact?> facts) {
    final present = facts.whereType<Fact>();
    return present.where((f) => !f.isGuess).firstOrNull ?? present.firstOrNull;
  }

  static OperatingSystem? _os(
      DiscoveredDevice d, DeviceKind kind, String? brand, String? family, String host, _Signals rules) {
    OperatingSystem known(String name, {String? version}) =>
        OperatingSystem(name, vendor: _osVendor[name], version: version, confidence: Confidence.known);
    OperatingSystem likely(String name) => OperatingSystem(name, vendor: _osVendor[name], confidence: Confidence.likely);
    final ruleOs = rules.os();

    // 1. The device's own SSDP server string.
    final server = d.server?.toLowerCase() ?? '';
    final android = RegExp(r'android[\s-]?(\d+)').firstMatch(server);
    if (android != null) return known('Android', version: android.group(1));
    if (server.contains('windows')) return known('Windows');
    if (server.contains('darwin')) return known(_appleOs(family) ?? 'macOS');
    if (server.contains('tizen') || server.contains('samsung-linux')) return known('Tizen');

    // 2. What the device said in mDNS (rule pack: macOS version, ESPHome…).
    if (ruleOs != null && !ruleOs.isGuess) return ruleOs;

    // 3. An Apple product the device named itself.
    final appleOs = brand == 'Apple' ? _appleOs(family) : null;
    if (appleOs != null && d.model != null) return known(appleOs);

    if (server.contains('linux')) return known('Linux');

    // 4. Hostname conventions.
    if (RegExp(r'^(desktop|laptop)-[a-z0-9]{7}\b').hasMatch(host)) return likely('Windows');
    if (host.contains('iphone')) return likely('iOS');
    if (host.contains('ipad')) return likely('iPadOS');
    if (RegExp(r'macbook|imac|mac-?mini|mac-?studio').hasMatch(host)) return likely('macOS');
    if (RegExp(r'^android-|galaxy|pixel').hasMatch(host)) return likely('Android');
    if (appleOs != null) return likely(appleOs);

    // 5. Rule-pack guesses (NetBIOS name, services with the TTL).
    if (ruleOs != null) return ruleOs;

    // 6. What kind of device it is, and who made it.
    if (kind == DeviceKind.mobile && _androidBrands.contains(brand)) return likely('Android');
    if (_linuxBrands.contains(brand)) return likely('Linux');

    // 7. Initial TTL: Windows starts at 128. 64 (Linux, Android, Apple) and
    // 255 (network gear, embedded) are too broad to name an OS.
    final ttl = d.ttl;
    if (ttl != null && ttl > 64 && ttl <= 128) return likely('Windows');
    return null;
  }

  static const _osVendor = {
    'Windows': 'Microsoft',
    'Android': 'Google',
    'iOS': 'Apple',
    'iPadOS': 'Apple',
    'macOS': 'Apple',
    'tvOS': 'Apple',
    'audioOS': 'Apple',
    'Tizen': 'Samsung',
  };
  static const _androidBrands = {'Google', 'Samsung', 'OnePlus', 'Xiaomi', 'Lenovo'};
  static const _linuxBrands = {'Proxmox', 'Synology', 'QNAP', 'Raspberry Pi', 'Ubiquiti'};

  static String? _appleOs(String? family) => switch (family) {
        'iPhone' => 'iOS',
        'iPad' => 'iPadOS',
        'MacBook' || 'iMac' || 'Mac' => 'macOS',
        'Apple TV' => 'tvOS',
        'HomePod' => 'audioOS',
        _ => null,
      };

  /// "MacBookPro18,1" → "MacBook Pro". The pattern takes every letter
  /// before the digits, so "MacBookPro" never falls back to "MacBook".
  static String? _appleModel(String? model) {
    final m = model == null ? null : RegExp(r'^([A-Za-z]+)\d+,\d+$').firstMatch(model.trim());
    if (m == null) return null;
    final id = m.group(1)!;
    return RulePack.active.appleModels[id];
  }

  static Fact? _brandFromHostname(String host) {
    if (RegExp(r'iphone|ipad|macbook|imac').hasMatch(host)) return const Fact('Apple', Confidence.likely);
    if (host.contains('galaxy')) return const Fact('Samsung', Confidence.likely);
    if (host.contains('pixel')) return const Fact('Google', Confidence.likely);
    return null;
  }

  static String? _family(String? brand, String model) {
    final m = model.toLowerCase().replaceAll(RegExp(r'[-_]'), ' ');
    for (final r in RulePack.active.family) {
      if ((brand == null || r.brand == brand) && r.pattern.hasMatch(m)) return r.family;
    }
    return null;
  }

  /// "HP OfficeJet Pro 9010 series" with brand HP → "OfficeJet Pro 9010 series".
  static String _withoutBrand(String model, String? brand) {
    if (brand == null) return model;
    final prefix = '${brand.toLowerCase()} ';
    return model.toLowerCase().startsWith(prefix) && model.length > prefix.length
        ? model.substring(prefix.length)
        : model;
  }

  /// "Linux/5.15, UPnP/1.0, Chromecast/1.6": software, not a model. Older
  /// cores stored this in `model`.
  static bool _isServerBanner(String s) => s.contains('UPnP/');
}

/// The rule-pack matches for one device, per output field: the first rule
/// the device stated itself (known) wins over earlier guesses.
class _Signals {
  _Signals(this.matches);
  final List<SignalMatch> matches;

  SignalMatch? _pick(String key) {
    SignalMatch? guess;
    for (final m in matches) {
      if (!m.set.containsKey(key)) continue;
      if (m.confidence != Confidence.likely) return m;
      guess ??= m;
    }
    return guess;
  }

  Fact? fact(String key) {
    final m = _pick(key);
    return m == null ? null : Fact(m.set[key]!, m.confidence);
  }

  OperatingSystem? os() {
    final m = _pick('os');
    if (m == null) return null;
    final name = m.set['os']!;
    return OperatingSystem(name,
        vendor: Recognizer._osVendor[name], version: m.set['osVersion'], confidence: m.confidence);
  }
}
