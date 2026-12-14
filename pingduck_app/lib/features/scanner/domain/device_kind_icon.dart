import 'package:material_ui/material_ui.dart';

import 'device_kind.dart';

extension DeviceKindIcon on DeviceKind {
  IconData get icon => switch (this) {
        DeviceKind.gateway => Icons.router_outlined,
        DeviceKind.network => Icons.hub_outlined,
        DeviceKind.nas => Icons.dns_outlined,
        DeviceKind.workstation => Icons.laptop_outlined,
        DeviceKind.mobile => Icons.smartphone_outlined,
        DeviceKind.media => Icons.tv_outlined,
        DeviceKind.speaker => Icons.speaker_outlined,
        DeviceKind.printer => Icons.print_outlined,
        DeviceKind.iot => Icons.lightbulb_outline,
        DeviceKind.virtual => Icons.memory_outlined,
        DeviceKind.unknown => Icons.devices_other_outlined,
      };
}
