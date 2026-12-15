import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/pd_widgets.dart';
import '../../shell/app_shell.dart';
import '../../tools/presentation/tools_screen.dart';
import 'health_widgets.dart';

/// Overview's "Network health" summary.
class HealthCard extends ConsumerWidget {
  const HealthCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => PdPanel(
        title: 'Network health',
        icon: Icons.health_and_safety_outlined,
        child: CheckStatus(
          onDetails: () {
            ref.read(activeToolProvider.notifier).open(Tool.health);
            ref.read(appTabProvider.notifier).go(AppTab.tools);
          },
        ),
      );
}
