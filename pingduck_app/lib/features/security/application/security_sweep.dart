/// The network check the user starts: ports on every online device, the web
/// pages on them, and the router's port mappings. It costs no scan quota.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ffi/scanner_bridge.dart';
import '../../scanner/application/scan_controller.dart';
import '../../scanner/domain/discovered_device.dart';
import '../domain/port_catalog.dart';
import '../domain/probes.dart';
import 'health.dart';
import 'http_probe.dart';
import 'upnp_mappings.dart';

typedef HttpProber = Future<HttpProbe?> Function(String ip, int port, {required String cidr});
typedef MappingReader = Future<UpnpResult?> Function({
  required String gatewayIp,
  String? location,
  bool Function()? cancelled,
});

final httpProberProvider = Provider<HttpProber>((ref) => httpProbe);
final mappingReaderProvider = Provider<MappingReader>((ref) => readPortMappings);

enum SweepPhase { idle, running, done, cancelled, failed }

class SweepState {
  const SweepState({
    this.phase = SweepPhase.idle,
    this.checked = 0,
    this.total = 0,
    this.error,
    this.routerUnread = false,
  });

  final SweepPhase phase;
  final int checked;
  final int total;
  final String? error;

  /// The router should have answered about its port mappings but didn't.
  final bool routerUnread;

  bool get isRunning => phase == SweepPhase.running;
}

final securitySweepProvider = NotifierProvider<SecuritySweep, SweepState>(SecuritySweep.new);

class SecuritySweep extends Notifier<SweepState> {
  static const concurrency = 6;
  static const portTimeout = Duration(milliseconds: 600);

  /// Elasticsearch speaks HTTP, so a probe tells whether it asks for a login.
  static const _probedPorts = [...webPorts, 9200];

  /// Which run is current; a cancelled or replaced one drops its results.
  int _run = 0;

  @override
  SweepState build() {
    // A check belongs to the network it started on: stop it, and drop its
    // messages, when another one comes up.
    ref.listen(scanControllerProvider.select((s) => (s.networkId, s.lan?.key)), (_, _) {
      _run++;
      state = const SweepState();
    });
    return const SweepState();
  }

  void cancel() {
    if (!state.isRunning) return;
    _run++;
    state = SweepState(phase: SweepPhase.cancelled, checked: state.checked, total: state.total);
    ref.invalidate(securityDataProvider);
  }

  Future<void> run() async {
    if (state.isRunning) return;
    final run = ++_run;
    bool stale() => !ref.mounted || run != _run;
    state = const SweepState(phase: SweepPhase.running);

    final scan = ref.read(scanControllerProvider);
    final networkId = scan.networkId;
    final store = ref.read(localStoreProvider);
    try {
      final lan = await ref.read(scannerBridgeProvider).lanInfo();
      if (stale()) return;
      // Only ever probe the network the device list belongs to.
      if (networkId == null || lan == null || lan.key != scan.lan?.key || scan.isScanning) {
        return _fail('Scan this network first, then run the check.');
      }
      final targets = [
        for (final d in scan.devices.values)
          if ((d.isOnline || d.ip == lan.gateway) && inCidr(d.ip, lan.cidr)) d,
      ];
      if (targets.isEmpty) return _fail('No devices are online. Scan this network first.');

      // Stored times have second precision; one time for the whole check.
      final at = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch ~/ 1000 * 1000);
      state = SweepState(phase: SweepPhase.running, total: targets.length);

      var next = 0, done = 0, reached = 0;
      Future<void> worker() async {
        while (!stale() && next < targets.length) {
          final d = targets[next++];
          if (await _checkHost(d, lan, networkId, at, stale)) reached++;
          if (stale()) return;
          state = SweepState(phase: SweepPhase.running, checked: ++done, total: targets.length);
        }
      }

      await Future.wait([for (var i = 0; i < math.min(concurrency, targets.length); i++) worker()]);
      if (stale()) return;
      if (reached == 0) return _fail("The check couldn't connect to any device.");

      final gateway = lan.gateway;
      final upnp = gateway == null
          ? UpnpResult.off
          : await ref.read(mappingReaderProvider)(
              gatewayIp: gateway,
              location: scan.devices[gateway]?.location,
              cancelled: stale,
            );
      if (stale()) return;
      await store.finishSecurityCheck(networkId, at, upnpEnabled: upnp?.enabled, mappings: upnp?.mappings);
      if (stale()) return;
      ref.invalidate(securityDataProvider);
      state = SweepState(phase: SweepPhase.done, checked: done, total: targets.length, routerUnread: upnp == null);
    } on Object catch (e) {
      if (!stale()) _fail(e is ScanFailure ? 'The check stopped: ${e.message}' : 'The check stopped unexpectedly.');
    }
  }

  void _fail(String message) => state = SweepState(phase: SweepPhase.failed, error: message);

  /// False when the port scan couldn't run; what was stored then stays.
  Future<bool> _checkHost(
    DiscoveredDevice d,
    LanInfo lan,
    int networkId,
    DateTime at,
    bool Function() stale,
  ) async {
    final Set<int> open;
    try {
      open = await ref.read(scannerBridgeProvider).openPorts(d.ip, securityPorts, timeout: portTimeout);
    } on ScanFailure {
      return false;
    }
    if (stale()) return true;
    final probe = ref.read(httpProberProvider);
    final probes = await Future.wait([
      for (final port in _probedPorts)
        if (open.contains(port)) probe(d.ip, port, cidr: lan.cidr),
    ]);
    if (stale()) return true;
    final results = probes.nonNulls.toList();
    // The screen first, so a scan saving its devices meanwhile saves these too.
    ref.read(scanControllerProvider.notifier).applyPorts(networkId, d.ip, open, results, at);
    await ref.read(localStoreProvider).savePorts(networkId, d.ip, open, results, at);
    return true;
  }
}
