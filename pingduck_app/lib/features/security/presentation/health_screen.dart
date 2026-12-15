import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pingduck_theme.dart';
import '../../../core/widgets/pd_widgets.dart';
import '../../scanner/application/scan_controller.dart';
import '../../tools/presentation/tools_screen.dart';
import '../application/health.dart';
import '../domain/checks.dart';
import '../domain/probes.dart';
import 'health_widgets.dart';

/// Network health tool: the findings by severity, the ports the router
/// forwards, and what the user marked as expected.
class HealthTool extends ConsumerWidget {
  const HealthTool({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(networkHealthProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ToolBreadcrumb(Tool.health),
        const SizedBox(height: 8),
        const PdPanel(child: CheckStatus()),
        if (health != null) ...[
          for (final severity in Severity.values)
            if (health.count(severity) > 0) ...[
              _Heading(severity.label),
              for (final f in health.active.where((f) => f.severity == severity)) FindingTile(f),
            ],
          if (health.checkedAt != null) ...[
            const _Heading('Ports opened on your router'),
            _Mappings(health),
          ],
          if (health.expected.isNotEmpty) ...[
            const _Heading('Expected'),
            for (final f in health.expected) FindingTile(f),
          ],
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(text.toUpperCase(), style: PdText.labelLg),
      );
}

/// Every UPnP port mapping, risky or not.
class _Mappings extends ConsumerWidget {
  const _Mappings(this.health);
  final NetworkHealth health;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (health.mappings.isEmpty) {
      return Text(
        health.upnpEnabled
            ? 'UPnP is on, and no ports are forwarded right now.'
            : "Your router didn't offer a port list over UPnP.",
        style: PdText.bodySm,
      );
    }
    final devices = ref.watch(scanControllerProvider).devices;
    String target(PortMapping m) => devices[m.internalClient]?.displayName ?? cleanText(m.internalClient);
    return PdPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final m in health.mappings)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${m.externalPort}/${m.protocol} → ${target(m)}:${m.internalPort}'
                    '${m.enabled ? '' : ' (off)'}',
                    style: PdText.codeLg,
                  ),
                  if (cleanText(m.description).isNotEmpty) Text(cleanText(m.description), style: PdText.bodySm),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
