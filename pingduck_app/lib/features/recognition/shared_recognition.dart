import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/local_storage.dart';
import '../auth/account_auth.dart';
import '../auth/session.dart';
import '../scanner/application/scan_controller.dart';
import '../scanner/domain/discovered_device.dart';

/// Layer 3 of device recognition (.claude/plans/shared-recognition.md): the
/// labels users save, pooled across accounts by fingerprint (fingerprint.dart).

/// Local setting; anything but '0' means on. Off means no lookups and no votes.
const deviceRecognitionKey = 'device_recognition';

/// How long an answer, or the lack of one, is kept before asking again.
const communityTtl = Duration(days: 7);

/// The `recognize` RPC's batch limit.
const recognizeBatch = 256;

/// The server's limit; a longer fingerprint can't have votes.
const _maxFingerprint = 1024;

/// The two shared recognition RPCs.
abstract interface class RecognitionRepository {
  /// The signed-in account's answer for [fingerprint]; an empty [label] takes
  /// it back.
  Future<void> vote(String fingerprint, DeviceLabel label);

  /// The agreed labels, only for the fingerprints that have one. At most
  /// [recognizeBatch] per call.
  Future<Map<String, DeviceLabel>> recognize(List<String> fingerprints);
}

class SupabaseRecognitionRepository implements RecognitionRepository {
  @override
  Future<void> vote(String fingerprint, DeviceLabel label) => Supabase.instance.client.rpc(
        'vote_recognition',
        params: {'p_fingerprint': fingerprint, 'p_brand': label.brand, 'p_model': label.model, 'p_os': label.os},
      );

  @override
  Future<Map<String, DeviceLabel>> recognize(List<String> fingerprints) async {
    final rows = await (await signedInClient()).rpc('recognize', params: {'p_fingerprints': fingerprints});
    return {
      for (final r in rows as List)
        r['fingerprint'] as String:
            DeviceLabel(brand: r['brand'] as String?, model: r['model'] as String?, os: r['os'] as String?),
    };
  }
}

/// Votes and lookups. Both are best-effort: offline, or without a server, they
/// do nothing and never throw, so callers don't wait on them.
class SharedRecognitionService {
  SharedRecognitionService(this._ref);
  final Ref _ref;

  /// Fingerprints a running lookup is already asking about.
  final _asking = <String>{};

  // Both methods read their providers before the first await: the app may be
  // gone by the time a background call resumes.
  static Future<bool> _enabled(LocalStore store) async => await store.setting(deviceRecognitionKey) != '0';

  /// Whether this install has an account to vote with (not anonymous).
  bool get signedIn {
    try {
      return _ref.read(accountAuthProvider).accountId != null;
    } catch (_) {
      return false; // Supabase isn't initialized.
    }
  }

  /// Sends the label the user saved for [fingerprint]; an empty one (RESET)
  /// takes their vote back.
  Future<void> vote(String fingerprint, DeviceLabel label) async {
    try {
      if (fingerprint.length > _maxFingerprint || !signedIn) return;
      final store = _ref.read(localStoreProvider);
      final repo = _ref.read(recognitionRepositoryProvider);
      if (!await _enabled(store)) return;
      await repo.vote(
        fingerprint,
        DeviceLabel(brand: _cut(label.brand, 64), model: _cut(label.model, 128), os: _cut(label.os, 64)),
      );
    } catch (e) {
      debugPrint('shared recognition: vote: $e');
    }
  }

  /// Asks the server about the [fingerprints] not asked about in the last
  /// [communityTtl], caches the answers and refreshes [communityLabelsProvider].
  Future<void> lookup(Iterable<String> fingerprints) async {
    final mine = <String>{};
    var changed = false;
    try {
      final wanted = {for (final f in fingerprints) if (f.length <= _maxFingerprint) f};
      if (wanted.isEmpty) return;
      final store = _ref.read(localStoreProvider);
      final repo = _ref.read(recognitionRepositoryProvider);
      if (!await _enabled(store)) return;
      final now = DateTime.now();
      final fresh = await store.communityAskedSince(now.subtract(communityTtl));
      mine.addAll(wanted.difference(fresh).difference(_asking));
      _asking.addAll(mine);
      final ask = mine.toList();
      for (var i = 0; i < ask.length; i += recognizeBatch) {
        if (!await _enabled(store)) break; // switched off meanwhile
        final batch = ask.skip(i).take(recognizeBatch).toList();
        final answers = await repo.recognize(batch);
        await store.cacheCommunity({for (final f in batch) f: answers[f]}, now);
        changed = true;
      }
    } catch (e) {
      // Nothing is cached for a failed call, so the next scan asks again.
      debugPrint('shared recognition: lookup: $e');
    } finally {
      _asking.removeAll(mine);
      if (changed && _ref.mounted) _ref.invalidate(communityLabelsProvider);
    }
  }

  /// The server counts characters, so this cuts between code points.
  static String? _cut(String? s, int max) =>
      s == null || s.length <= max ? s : String.fromCharCodes(s.runes.take(max)).trim();
}

final recognitionRepositoryProvider = Provider<RecognitionRepository>((ref) => SupabaseRecognitionRepository());

final sharedRecognitionProvider = Provider<SharedRecognitionService>(SharedRecognitionService.new);

/// The Settings → Device recognition switch.
final deviceRecognitionProvider = FutureProvider<bool>(
  (ref) async => await ref.read(localStoreProvider).setting(deviceRecognitionKey) != '0',
);

/// Cached answers from other users, by fingerprint; empty while the switch is
/// off. An answer older than [communityTtl] stays until a lookup replaces it,
/// so names don't vanish offline.
final communityLabelsProvider = FutureProvider<Map<String, DeviceLabel>>((ref) async {
  final enabled = ref.watch(deviceRecognitionProvider.future);
  final store = ref.watch(localStoreProvider);
  return await enabled ? store.cachedCommunityLabels() : const {};
});
