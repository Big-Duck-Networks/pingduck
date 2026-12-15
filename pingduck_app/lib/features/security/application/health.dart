/// The findings for the network on screen: stored check results, evaluated
/// against the current device list.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/local_storage.dart';
import '../../recognition/fingerprint.dart';
import '../../recognition/learned_labels.dart';
import '../../recognition/recognition.dart';
import '../../recognition/rule_pack_updater.dart';
import '../../recognition/shared_recognition.dart';
import '../../scanner/application/scan_controller.dart';
import '../../scanner/domain/discovered_device.dart';
import '../domain/checks.dart';
import '../domain/probes.dart';

/// What the database holds about a network's last check.
final securityDataProvider = FutureProvider.family<NetworkSecurity, int>(
  (ref, networkId) => ref.watch(localStoreProvider).securityOf(networkId),
);

class NetworkHealth {
  const NetworkHealth({
    this.checkedAt,
    this.active = const [],
    this.expected = const [],
    this.mappings = const [],
    this.upnpEnabled = false,
  });

  /// When the last complete check started; null before the first.
  final DateTime? checkedAt;
  final List<Finding> active;

  /// Findings the user marked as expected.
  final List<Finding> expected;
  final List<PortMapping> mappings;
  final bool upnpEnabled;

  int count(Severity severity) => active.where((f) => f.severity == severity).length;

  /// "2 to fix", "3 to review"; empty when there is nothing.
  List<(Severity, String)> get counts => [
        for (final (severity, words) in const [
          (Severity.high, 'to fix'),
          (Severity.medium, 'to review'),
          (Severity.info, 'worth knowing'),
        ])
          if (count(severity) > 0) (severity, '${count(severity)} $words'),
      ];
}

/// Null until a network is on screen and its results are loaded.
final networkHealthProvider = Provider<NetworkHealth?>((ref) {
  final scan = ref.watch(scanControllerProvider);
  final networkId = scan.networkId;
  if (networkId == null) return null;
  final data = ref.watch(securityDataProvider(networkId)).value;
  if (data == null) return null;
  ref.watch(rulePackProvider); // names and kinds come from the rules
  final taught = ref.watch(learnedLabelsProvider).value;
  final community = ref.watch(communityLabelsProvider).value;
  final checkedAt = data.checkedAt;

  SnapshotDevice snapshot(DiscoveredDevice d) {
    final kind = scan.kindOf(d);
    final at = d.portsScannedAt;
    final checked = at != null && (checkedAt == null || !at.isBefore(checkedAt));
    if (!checked) return SnapshotDevice(d, kind: kind, checked: false);
    final fingerprint = Fingerprint.of(d);
    return SnapshotDevice(
      d,
      kind: kind,
      recognition: Recognizer.of(d, kind, learned: taught?[fingerprint], community: community?[fingerprint]),
    );
  }

  final split = splitDismissed(
    evaluate(NetworkSnapshot(
      devices: [for (final d in scan.devices.values) snapshot(d)],
      mappings: data.mappings,
      gatewayIp: scan.lan?.gateway ?? data.gateway,
      upnpEnabled: data.upnpEnabled,
    )),
    data.dismissed,
  );
  return NetworkHealth(
    checkedAt: checkedAt,
    active: split.active,
    expected: split.expected,
    mappings: data.mappings,
    upnpEnabled: data.upnpEnabled,
  );
});

/// Marks [finding] as expected, or takes that back.
Future<void> setExpected(WidgetRef ref, Finding finding, bool expected) async {
  final networkId = ref.read(scanControllerProvider).networkId;
  if (networkId == null) return;
  final store = ref.read(localStoreProvider);
  expected
      ? await store.dismissFinding(networkId, finding.key, finding.facts)
      : await store.restoreFinding(networkId, finding.key);
  ref.invalidate(securityDataProvider);
}
