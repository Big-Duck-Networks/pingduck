import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pingduck_app/core/theme/pingduck_theme.dart';
import 'package:pingduck_app/features/auth/account_auth.dart';
import 'package:pingduck_app/features/device_details/application/diagnostics_controller.dart';
import 'package:pingduck_app/features/device_details/presentation/inspector_screen.dart';
import 'package:pingduck_app/features/scanner/application/scan_controller.dart';
import 'package:pingduck_app/features/security/application/security_sweep.dart';
import 'package:pingduck_app/features/security/application/upnp_mappings.dart';
import 'package:pingduck_app/features/security/domain/probes.dart';
import 'package:pingduck_app/features/security/presentation/health_card.dart';
import 'package:pingduck_app/features/security/presentation/health_screen.dart';
import 'package:pingduck_app/features/security/presentation/health_widgets.dart';
import 'package:pingduck_app/features/shell/app_shell.dart';
import 'package:pingduck_app/features/subscription/presentation/paywall_screen.dart';
import 'package:pingduck_app/features/tools/presentation/tools_screen.dart';
import 'package:pingduck_app/services/billing.dart';
import 'package:pingduck_app/services/local_storage.dart';
import 'package:pingduck_app/services/plan.dart';

import 'fakes.dart';

const _telnet = 'finding_port:10.42.0.5:23';

const _forwarding = UpnpResult(
  enabled: true,
  mappings: [
    PortMapping(
      externalPort: 27015,
      protocol: 'UDP',
      internalClient: '10.42.0.5',
      internalPort: 27015,
      description: 'Game server',
    ),
  ],
);

void main() {
  late FakeBridge bridge;
  late LocalStore store;
  late int net;
  late FakeAuth auth;
  late ProviderContainer container;

  /// The network on screen has a router and a PC with Telnet open.
  Future<void> pump(
    WidgetTester tester,
    Widget body, {
    Plan plan = Plan.free,
    bool explained = true,
    UpnpResult router = _forwarding,
  }) async {
    tester.view.physicalSize = const Size(1080, 3600);
    addTearDown(tester.view.reset);
    bridge = FakeBridge()..open = {23};
    auth = FakeAuth(accounts: {'me@example.invalid': 'pw'});
    store = memoryStore();
    addTearDown(store.close);
    final devices = [dev('10.42.0.5', hostname: 'oldbox')];
    await tester.runAsync(() async {
      net = await store.networkFor(key: testLan.key, cidr: testLan.cidr, gateway: testLan.gateway);
      await store.saveDevices(net, devices);
      if (explained) await store.setSetting(explainedCheckKey, '1');
      await auth.signIn('me@example.invalid', 'pw');
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        scannerBridgeProvider.overrideWithValue(bridge),
        restoredScanProvider.overrideWithValue(
          ScanState(lan: testLan, networkId: net, devices: {for (final d in devices) d.ip: d}),
        ),
        planRepositoryProvider.overrideWithValue(FakePlanRepository([plan])),
        accountAuthProvider.overrideWithValue(auth),
        billingProvider.overrideWithValue(FakeBilling()),
        httpProberProvider.overrideWithValue((ip, port, {required cidr}) async => HttpProbe(port: port, status: 200)),
        mappingReaderProvider.overrideWithValue(({required gatewayIp, location, cancelled}) async => router),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          ref.watch(currentPlanProvider);
          return MaterialApp(theme: PingDuckTheme.light(), home: Scaffold(body: body));
        },
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> runCheck(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('run_check')));
    await tester.pumpAndSettle();
  }

  testWidgets('the first check explains itself, once', (tester) async {
    await pump(tester, const HealthCard(), explained: false);
    expect(find.text('NETWORK HEALTH'), findsOneWidget);
    expect(find.text('Not checked yet.'), findsOneWidget);

    await runCheck(tester);
    expect(find.textContaining('connects to common ports'), findsOneWidget);
    expect(find.textContaining('work and school networks'), findsOneWidget);
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(bridge.probedPorts, isNull);

    await runCheck(tester);
    await tester.tap(find.text('RUN CHECK').last);
    await tester.pumpAndSettle();
    expect(bridge.probedPorts, isNotEmpty);

    await runCheck(tester);
    expect(find.textContaining('connects to common ports'), findsNothing);
  });

  testWidgets('the card shows the last check and counts, and opens the findings', (tester) async {
    await pump(tester, const HealthCard());
    await runCheck(tester);

    expect(find.text('Last checked just now.'), findsOneWidget);
    expect(find.text('1 to fix'), findsOneWidget);
    expect(find.text('1 to review'), findsOneWidget);
    expect(find.text('1 worth knowing'), findsOneWidget);
    expect(find.text('All clear'), findsNothing);

    await tester.tap(find.byKey(const Key('health_details')));
    await tester.pumpAndSettle();
    expect(container.read(activeToolProvider), Tool.health);
    expect(container.read(appTabProvider), AppTab.tools);
  });

  testWidgets('a clean check says All clear', (tester) async {
    await pump(tester, const HealthCard(), router: UpnpResult.off);
    bridge.open = {};
    await runCheck(tester);

    expect(find.text('All clear'), findsOneWidget);
    expect(find.textContaining('to fix'), findsNothing);
  });

  testWidgets('the screen groups findings and lists every port mapping', (tester) async {
    await pump(tester, const HealthTool());
    await runCheck(tester);

    expect(find.text('TO FIX'), findsOneWidget);
    expect(find.text('TO REVIEW'), findsOneWidget);
    expect(find.text('WORTH KNOWING'), findsOneWidget);
    expect(find.text('Telnet is open on oldbox'), findsOneWidget);
    expect(find.text('oldbox has a port open to the internet'), findsOneWidget);
    expect(find.text('PORTS OPENED ON YOUR ROUTER'), findsOneWidget);
    expect(find.text('27015/UDP → oldbox:27015'), findsOneWidget);
    expect(find.text('Game server'), findsOneWidget);
    expect(find.text('EXPECTED'), findsNothing);
  });

  testWidgets('Free sees every title and why; how to fix and dismissals open the paywall', (tester) async {
    await pump(tester, const HealthTool());
    await runCheck(tester);
    await tester.tap(find.byKey(const Key(_telnet)));
    await tester.pumpAndSettle();

    expect(find.textContaining('sends the password unencrypted'), findsOneWidget);
    expect(find.textContaining("Turn Telnet off"), findsNothing);
    expect(find.text('UNLOCK HOW TO FIX'), findsOneWidget);

    await tester.tap(find.byKey(const Key('unlock_fix')));
    await tester.pumpAndSettle();
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(find.text('Network security checks'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('mark_expected')));
    await tester.pumpAndSettle();
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect((await tester.runAsync(() => store.securityOf(net)))!.dismissed, isEmpty);
  });

  testWidgets('Premium reads how to fix, marks a finding as expected and takes it back', (tester) async {
    await pump(tester, const HealthTool(), plan: Plan.premium);
    await runCheck(tester);
    await tester.tap(find.byKey(const Key(_telnet)));
    await tester.pumpAndSettle();

    expect(find.textContaining('Turn Telnet off'), findsOneWidget);
    expect(find.byKey(const Key('unlock_fix')), findsNothing);
    await tester.tap(find.byKey(const Key('mark_expected')));
    await tester.pumpAndSettle();

    expect(find.text('EXPECTED'), findsOneWidget);
    expect(find.text('TO FIX'), findsNothing);
    expect(find.text('1 to fix'), findsNothing);

    await tester.tap(find.byKey(const Key(_telnet)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mark_expected')));
    await tester.pumpAndSettle();
    expect(find.text('EXPECTED'), findsNothing);
    expect(find.text('1 to fix'), findsOneWidget);
  });

  testWidgets('a finding opens its device in Node Inspect', (tester) async {
    await pump(tester, const HealthTool());
    await runCheck(tester);
    await tester.tap(find.byKey(const Key(_telnet)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('finding_device')));
    await tester.pumpAndSettle();

    expect(container.read(selectedDeviceProvider), '10.42.0.5');
    expect(container.read(activeToolProvider), Tool.nodeInspect);
  });

  testWidgets('Node Inspect shows the stored ports, when they were checked and the findings', (tester) async {
    await pump(tester, const NodeInspectTool());
    await tester.runAsync(() => container.read(securitySweepProvider.notifier).run());
    container.read(selectedDeviceProvider.notifier).select('10.42.0.5');
    await tester.pumpAndSettle();

    expect(find.text('NETWORK HEALTH'), findsOneWidget);
    expect(find.text('Telnet is open on oldbox'), findsOneWidget);
    expect(find.text('From the network check just now.'), findsOneWidget);
    expect(find.text('23/TCP'), findsOneWidget);
    expect(find.text('1 open'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('NETWORK HEALTH')).dy,
      lessThan(tester.getTopLeft(find.text('PORT MATRIX RECON')).dy),
    );
  });

  test('my_plan() says whether security checks are included', () {
    expect(Plan.fromRow({'code': 'premium', 'name': 'Premium', 'security_checks': true}).securityChecks, isTrue);
    expect(Plan.fromRow({'code': 'free', 'name': 'Free', 'security_checks': false}).securityChecks, isFalse);
    expect(Plan.free.securityChecks, isFalse);
    expect(Plan.premium.securityChecks, isTrue);
  });
}
