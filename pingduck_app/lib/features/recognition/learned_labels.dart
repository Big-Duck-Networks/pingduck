import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../scanner/application/scan_controller.dart';
import '../scanner/domain/device_kind.dart';
import '../scanner/domain/discovered_device.dart';
import 'fingerprint.dart';
import 'recognition.dart';
import 'rule_pack.dart';

/// Labels the user taught, by device fingerprint (fingerprint.dart).
/// Invalidated whenever a label is saved or the inventory is cleared.
final learnedLabelsProvider = FutureProvider<Map<String, DeviceLabel>>(
  (ref) => ref.watch(localStoreProvider).learned(),
);

/// [Recognizer.of] for a device in a list, with the labels taught and shared
/// for its fingerprint ([taught], [community]: the values of
/// [learnedLabelsProvider] and communityLabelsProvider, watched in the
/// screen's build). Remembered per device object (scans replace the
/// object when anything changes), so long lists don't re-match every row on
/// each frame.
Recognition recognitionOf(
  DiscoveredDevice d,
  DeviceKind kind,
  Map<String, DeviceLabel>? taught,
  Map<String, DeviceLabel>? community,
) {
  final fingerprint = Fingerprint.of(d);
  final learned = fingerprint == null ? null : taught?[fingerprint];
  final shared = fingerprint == null ? null : community?[fingerprint];
  final hit = _memo[d];
  if (hit != null &&
      hit.learned == learned &&
      hit.shared == shared &&
      hit.kind == kind &&
      identical(hit.pack, RulePack.active)) {
    return hit.recognition;
  }
  final r = Recognizer.of(d, kind, learned: learned, community: shared);
  _memo[d] = (learned: learned, shared: shared, kind: kind, pack: RulePack.active, recognition: r);
  return r;
}

final _memo =
    Expando<({DeviceLabel? learned, DeviceLabel? shared, DeviceKind kind, RulePack pack, Recognition recognition})>();
