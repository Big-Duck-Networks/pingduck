import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/supabase_config.dart';
import 'rule_pack.dart';

/// Ed25519 public key (base64, 32 bytes) that published rule packs are signed
/// for. `dart run tool/sign_rules.dart --keygen` prints a pair. While empty,
/// the app never downloads or loads a remote pack.
const rulePackPublicKey = 'iYNr5H84yNgI9kUYa1ryZK3AuBpG6XgFAETW/hUmfaw=';

/// One GET: the status, the body (empty unless 200) and the ETag header.
typedef RulePackResponse = ({int status, List<int> body, String? etag});

typedef RulePackFetch = Future<RulePackResponse> Function(Uri url, {String? etag, required int maxBytes});

/// Keeps the recognition rules current: a signed pack in the public
/// `recognition` bucket, published by the publish-rules workflow. No account
/// is needed and nothing about the user or the network is sent.
///
/// A pack is only used when its signature verifies, [RulePack.parse] accepts
/// it and its version is higher than the pack in use. Every failure is
/// ignored and leaves that pack in place.
class RulePackUpdater {
  RulePackUpdater({
    this.publicKey = rulePackPublicKey,
    this.baseUrl = supabaseUrl,
    this.fetch = httpFetch,
    this.directory = getApplicationSupportDirectory,
    this.now = DateTime.now,
    this.onUpdate,
  });

  final String publicKey;
  final String baseUrl;
  final RulePackFetch fetch;
  final Future<Directory> Function() directory;
  final DateTime Function() now;

  /// Called after a newer pack became [RulePack.active].
  final void Function()? onUpdate;

  static const interval = Duration(hours: 24);
  static const _maxSignatureBytes = 1024;

  // An app only reads the packs of the schema it understands.
  static const _checkedAtKey = 'rulePack.v${RulePack.schema}.checkedAt';
  static const _etagKey = 'rulePack.v${RulePack.schema}.etag';
  static const _etagVersionKey = 'rulePack.v${RulePack.schema}.etagVersion';

  Uri get packUrl => Uri.parse('$baseUrl/storage/v1/object/public/recognition/rules/v${RulePack.schema}/latest.json');

  Uri get signatureUrl => Uri.parse('$packUrl.sig');

  Future<void>? _running;

  /// Activates the pack stored by an earlier download, if it is newer than the
  /// one in use (at start, the bundled one). Reads the disk only.
  Future<void> loadCached() async {
    if (publicKey.isEmpty) return;
    try {
      final dir = await directory();
      final file = _packFile(dir);
      if (!await file.exists() || await file.length() > RulePack.maxBytes) return;
      final pack = await _verified(await file.readAsBytes(), await _signatureFile(dir).readAsBytes());
      if (pack != null && pack.version > RulePack.active.version) _activate(pack);
    } on Object catch (e) {
      debugPrint('stored recognition rules not loaded: $e');
    }
  }

  /// Asks for a newer pack, at most once per [interval].
  Future<void> maybeUpdate() => _running ??= _update().whenComplete(() => _running = null);

  Future<void> _update() async {
    if (publicKey.isEmpty) return;
    try {
      final dir = await directory();
      final prefs = await SharedPreferences.getInstance();
      final time = now().millisecondsSinceEpoch;
      final last = prefs.getInt(_checkedAtKey);
      // A time in the future means the clock was set back: check again.
      if (last != null && time >= last && time - last < interval.inMilliseconds) return;
      await prefs.setInt(_checkedAtKey, time);

      // The ETag only counts while the app still has that version or a newer
      // one; if the stored pack was lost, it is downloaded again.
      final etagVersion = prefs.getInt(_etagVersionKey);
      final etag = etagVersion != null && etagVersion <= RulePack.active.version ? prefs.getString(_etagKey) : null;
      final response = await fetch(packUrl, etag: etag, maxBytes: RulePack.maxBytes);
      if (response.status != HttpStatus.ok || response.body.length > RulePack.maxBytes) return;
      final signature = await fetch(signatureUrl, maxBytes: _maxSignatureBytes);
      if (signature.status != HttpStatus.ok) return;
      final pack = await _verified(response.body, signature.body);
      if (pack == null) return;

      if (pack.version > RulePack.active.version) {
        await _replace(_packFile(dir), response.body);
        await _replace(_signatureFile(dir), signature.body);
        _activate(pack);
      }
      // Saved last, so a download that failed is not answered with a 304.
      final newEtag = response.etag;
      if (newEtag != null) {
        await prefs.setString(_etagKey, newEtag);
        await prefs.setInt(_etagVersionKey, pack.version);
      }
    } on Object catch (e) {
      debugPrint('recognition rules not updated: $e');
    }
  }

  /// The pack in [body], or null when [signature] (base64 text) is not ours.
  Future<RulePack?> _verified(List<int> body, List<int> signature) async {
    final valid = await Ed25519().verify(
      body,
      signature: Signature(
        base64Decode(ascii.decode(signature).trim()),
        publicKey: SimplePublicKey(base64Decode(publicKey), type: KeyPairType.ed25519),
      ),
    );
    return valid ? RulePack.parse(utf8.decode(body)) : null;
  }

  void _activate(RulePack pack) {
    RulePack.active = pack;
    onUpdate?.call();
  }

  static File _packFile(Directory dir) => File('${dir.path}/rules_v${RulePack.schema}.json');

  static File _signatureFile(Directory dir) => File('${_packFile(dir).path}.sig');

  static Future<void> _replace(File file, List<int> bytes) async {
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsBytes(bytes, flush: true);
    await temp.rename(file.path);
  }

  /// [fetch] over `dart:io`. Stops reading past [maxBytes].
  static Future<RulePackResponse> httpFetch(Uri url, {String? etag, required int maxBytes}) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    Future<RulePackResponse> get() async {
      final request = await client.getUrl(url);
      if (etag != null) request.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
      final response = await request.close();
      final body = BytesBuilder(copy: false);
      if (response.statusCode == HttpStatus.ok) {
        await for (final chunk in response) {
          if (body.length + chunk.length > maxBytes) throw const FormatException('rule pack download too large');
          body.add(chunk);
        }
      }
      return (
        status: response.statusCode,
        body: body.takeBytes(),
        etag: response.headers.value(HttpHeaders.etagHeader),
      );
    }

    try {
      return await get().timeout(const Duration(seconds: 30));
    } finally {
      client.close(force: true);
    }
  }
}

/// [RulePack.active], for widgets: watch it to redraw when a newer pack loads.
final rulePackProvider = NotifierProvider<ActiveRulePack, RulePack>(ActiveRulePack.new);

class ActiveRulePack extends Notifier<RulePack> {
  @override
  RulePack build() => RulePack.active;

  void refresh() => state = RulePack.active;
}

final rulePackUpdaterProvider = Provider<RulePackUpdater>(
  (ref) => RulePackUpdater(onUpdate: () => ref.read(rulePackProvider.notifier).refresh()),
);
