/// What the Overview card, the Network health screen and Node Inspect share:
/// starting a check, its status, and a finding with its detail sheet.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pingduck_colors.dart';
import '../../../core/theme/pingduck_theme.dart';
import '../../../core/widgets/pd_widgets.dart';
import '../../../services/plan.dart';
import '../../scanner/application/scan_controller.dart';
import '../../scanner/presentation/overview_screen.dart' show inspect;
import '../../subscription/presentation/paywall_screen.dart';
import '../application/health.dart';
import '../application/security_sweep.dart';
import '../domain/checks.dart';

/// Setting: the person has read what a check does.
const explainedCheckKey = 'explainedSecurityCheck';

/// Runs the network check, explaining it first the one time.
Future<void> startCheck(BuildContext context, WidgetRef ref) async {
  final store = ref.read(localStoreProvider);
  final sweep = ref.read(securitySweepProvider.notifier);
  if (await store.setting(explainedCheckKey) != '1') {
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('BEFORE THE FIRST CHECK', style: PdText.labelLg),
        content: SingleChildScrollView(
          child: Text(
            'PingDuck connects to common ports on each device to see which are open, reads the web pages '
            "they serve and asks your router which ports it forwards. It doesn't try passwords or change "
            'anything.\n\n'
            'Some work and school networks treat this as an attack and may block your phone or raise an '
            'alarm. Only run it on a network you look after.',
            style: PdText.bodyMd,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('RUN CHECK')),
        ],
      ),
    );
    if (ok != true) return;
    await store.setSetting(explainedCheckKey, '1');
  }
  await sweep.run();
}

String checkedAgo(DateTime t, [DateTime? now]) {
  final d = (now ?? DateTime.now()).difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inHours < 1) return '${d.inMinutes} min ago';
  if (d.inDays < 1) return '${d.inHours} h ago';
  return 'on ${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
}

extension SeverityStyle on Severity {
  String get label => switch (this) {
        Severity.high => 'To fix',
        Severity.medium => 'To review',
        Severity.info => 'Worth knowing',
      };

  PdTone get tone => switch (this) {
        Severity.high => PdTone.critical,
        Severity.medium => PdTone.pending,
        Severity.info => PdTone.route,
      };

  Color get color => switch (this) {
        Severity.high => PingDuckColors.critical,
        Severity.medium => PingDuckColors.pending,
        Severity.info => PingDuckColors.route,
      };
}

/// Last check, counts by severity or "All clear", and Run check; while one
/// runs, its progress and Cancel.
class CheckStatus extends ConsumerWidget {
  const CheckStatus({super.key, this.onDetails});

  /// Shows a second button that opens the findings.
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sweep = ref.watch(securitySweepProvider);
    final health = ref.watch(networkHealthProvider);
    final scanned = ref.watch(scanControllerProvider.select((s) => s.networkId != null));
    final scanning = ref.watch(scanControllerProvider.select((s) => s.isScanning));
    final checkedAt = health?.checkedAt;
    final counts = health?.counts ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          checkedAt == null ? 'Not checked yet.' : 'Last checked ${checkedAgo(checkedAt)}.',
          style: PdText.bodySm,
        ),
        if (counts.isNotEmpty || checkedAt != null) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (severity, text) in counts) PdChip(text, tone: severity.tone),
              if (counts.isEmpty) const PdChip('All clear', tone: PdTone.live),
            ],
          ),
        ],
        const SizedBox(height: 12),
        if (sweep.isRunning) ...[
          LinearProgressIndicator(value: sweep.total == 0 ? null : sweep.checked / sweep.total),
          const SizedBox(height: 8),
          Text(
            sweep.total == 0 ? 'Getting ready…' : 'Checking ${sweep.checked} of ${sweep.total}',
            style: PdText.code,
          ),
          const SizedBox(height: 8),
          PdButton(
            label: 'Cancel',
            icon: Icons.close,
            onPressed: ref.read(securitySweepProvider.notifier).cancel,
          ),
        ] else ...[
          if (sweep.error != null) ...[
            Text(sweep.error!, style: PdText.bodySm.copyWith(color: PingDuckColors.critical)),
            const SizedBox(height: 8),
          ],
          if (sweep.routerUnread) ...[
            Text("Your router didn't answer about its open ports this time.", style: PdText.bodySm),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: PdButton(
                  key: const Key('run_check'),
                  label: 'Run check',
                  icon: Icons.play_arrow,
                  style: PdButtonStyle.primary,
                  onPressed: scanned && !scanning ? () => startCheck(context, ref) : null,
                ),
              ),
              if (onDetails != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: PdButton(
                    key: const Key('health_details'),
                    label: 'Details',
                    icon: Icons.chevron_right,
                    onPressed: onDetails,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// One finding in a list; tapping opens its detail sheet.
class FindingTile extends ConsumerWidget {
  const FindingTile(this.finding, {super.key, this.linkDevice = true});
  final Finding finding;

  /// Whether the sheet offers to open the device (Node Inspect is already on
  /// it).
  final bool linkDevice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final side = BorderSide(color: PingDuckColors.hairline);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        key: Key('finding_${finding.key}'),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => _FindingSheet(finding, linkDevice: linkDevice),
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: PingDuckColors.canvas,
            border: Border(
              left: BorderSide(color: finding.severity.color, width: 4),
              top: side,
              right: side,
              bottom: side,
            ),
          ),
          child: Row(
            children: [
              Expanded(child: Text(finding.title, style: PdText.bodyMd)),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 20, color: PingDuckColors.inkSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Why it matters for everyone; how to fix and "Mark as expected" need the
/// plan's security checks.
class _FindingSheet extends ConsumerWidget {
  const _FindingSheet(this.finding, {required this.linkDevice});
  final Finding finding;
  final bool linkDevice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final full = ref.watch(currentPlanProvider).value?.securityChecks ?? false;
    final expected = ref.watch(networkHealthProvider)?.expected.any((f) => f.key == finding.key) ?? false;
    final device = linkDevice
        ? ref.watch(scanControllerProvider).devices.values.where((d) => d.id == finding.deviceId).firstOrNull
        : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: PdChip(finding.severity.label, tone: finding.severity.tone, uppercase: true),
            ),
            const SizedBox(height: 8),
            Text(finding.title, style: PdText.headlineSm),
            const SizedBox(height: 8),
            Text(finding.why, style: PdText.bodyMd),
            const SizedBox(height: 16),
            Text('HOW TO FIX', style: PdText.labelMd),
            const SizedBox(height: 6),
            if (full)
              Text(finding.fix, style: PdText.bodyMd)
            else ...[
              Text('Step-by-step fixes are part of Premium.', style: PdText.bodySm),
              const SizedBox(height: 8),
              PdButton(
                key: const Key('unlock_fix'),
                label: 'Unlock how to fix',
                icon: Icons.lock_outline,
                style: PdButtonStyle.accent,
                onPressed: () => openPaywall(context, ref),
              ),
            ],
            const SizedBox(height: 16),
            if (device != null) ...[
              PdButton(
                key: const Key('finding_device'),
                label: 'Open ${device.displayName}',
                icon: Icons.memory_outlined,
                onPressed: () {
                  inspect(ref, device);
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
            ],
            PdButton(
              key: const Key('mark_expected'),
              label: expected ? 'Not expected any more' : 'Mark as expected',
              icon: expected
                  ? Icons.undo
                  : full
                      ? Icons.done
                      : Icons.lock_outline,
              // Taking a dismissal back is always allowed.
              onPressed: () async {
                if (!full && !expected) {
                  await openPaywall(context, ref);
                  return;
                }
                await setExpected(ref, finding, !expected);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
