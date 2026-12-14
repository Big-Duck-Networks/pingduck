import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/features/auth/account_auth.dart';
import 'package:pingduck_app/features/recognition/fingerprint.dart';
import 'package:pingduck_app/features/recognition/shared_recognition.dart';
import 'package:pingduck_app/features/scanner/application/scan_controller.dart';
import 'package:pingduck_app/features/scanner/domain/discovered_device.dart';
import 'package:pingduck_app/services/local_storage.dart';

import 'fakes.dart';

void main() {
  late LocalStore store;
  late FakeRecognitionRepository repo;
  late FakeAuth auth;
  late FakeBridge bridge;
  late ProviderContainer container;

  const lenovo = DeviceLabel(brand: 'Lenovo', model: 'ThinkCentre M70q');

  setUp(() {
    store = memoryStore();
    repo = FakeRecognitionRepository();
    auth = FakeAuth(accounts: {'me@example.invalid': 'pw'});
    bridge = FakeBridge();
    container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(store),
      recognitionRepositoryProvider.overrideWithValue(repo),
      accountAuthProvider.overrideWithValue(auth),
      scannerBridgeProvider.overrideWithValue(bridge),
      multicastLockProvider.overrideWithValue(FakeLock()),
      scanQuotaProvider.overrideWithValue(FakeQuota()),
    ]);
  });
  tearDown(() async {
    container.dispose();
    await store.close();
  });

  SharedRecognitionService service() => container.read(sharedRecognitionProvider);
  Future<Map<String, DeviceLabel>> shown() => container.read(communityLabelsProvider.future);
  Future<void> signIn() => auth.signIn('me@example.invalid', 'pw');
  Future<void> switchOff() => store.setSetting(deviceRecognitionKey, '0');

  group('vote', () {
    test('a signed-in account sends the label, and an empty one to take it back', () async {
      await signIn();
      await service().vote('v=pc', lenovo);
      await service().vote('v=pc', const DeviceLabel());
      expect(repo.votes, [('v=pc', lenovo), ('v=pc', const DeviceLabel())]);
    });

    test('an anonymous user sends nothing', () async {
      await service().vote('v=pc', lenovo);
      expect(repo.votes, isEmpty);
    });

    test('the switch turned off sends nothing', () async {
      await signIn();
      await switchOff();
      await service().vote('v=pc', lenovo);
      expect(repo.votes, isEmpty);
    });

    test('long labels are cut to what the server takes', () async {
      await signIn();
      await service().vote('v=pc', DeviceLabel(brand: 'b' * 80, model: 'm' * 200, os: 'o' * 64));
      final sent = repo.votes.single.$2;
      expect((sent.brand!.length, sent.model!.length, sent.os!.length), (64, 128, 64));
    });

    test('offline, or without Supabase, is silent', () async {
      await signIn();
      repo.offline = true;
      await service().vote('v=pc', lenovo);

      final bare = ProviderContainer(overrides: [localStoreProvider.overrideWithValue(store)]);
      addTearDown(bare.dispose);
      final real = bare.read(sharedRecognitionProvider);
      expect(real.signedIn, isFalse);
      await real.vote('v=pc', lenovo);
      await real.lookup(['v=pc']); // Supabase.instance throws; swallowed
      expect(await store.communityAskedSince(DateTime(2000)), isEmpty);
    });
  });

  group('lookup', () {
    test('caches answers and misses, and does not ask again', () async {
      repo.answers['v=pc'] = lenovo;
      expect(await shown(), isEmpty);
      await service().lookup(['v=pc', 'v=tv', 'v=pc']);
      expect(repo.batches, [
        ['v=pc', 'v=tv'],
      ]);
      expect(await shown(), {'v=pc': lenovo});

      await service().lookup(['v=pc', 'v=tv']);
      expect(repo.batches, hasLength(1));
      await service().lookup(['v=pc', 'v=nas']);
      expect(repo.batches.last, ['v=nas']);
    });

    test('asks again after 7 days, and a lost answer goes away', () async {
      final now = DateTime.now();
      await store.cacheCommunity({'v=old': lenovo}, now.subtract(const Duration(days: 8)));
      await store.cacheCommunity({'v=recent': lenovo}, now.subtract(const Duration(days: 6)));
      expect(await shown(), {'v=old': lenovo, 'v=recent': lenovo});

      await service().lookup(['v=old', 'v=recent']);
      expect(repo.batches, [
        ['v=old'],
      ]);
      expect(await shown(), {'v=recent': lenovo});
    });

    test('asks in batches of at most 256, skipping fingerprints too long to have votes', () async {
      await service().lookup([for (var i = 0; i < 600; i++) 'v=$i', 'x' * 1025]);
      expect([for (final b in repo.batches) b.length], [256, 256, 88]);
    });

    test('a failed call caches nothing, so the next one asks again', () async {
      repo.offline = true;
      await service().lookup(['v=pc']);
      repo
        ..offline = false
        ..answers['v=pc'] = lenovo;
      await service().lookup(['v=pc']);
      expect(repo.batches, hasLength(2));
      expect(await shown(), {'v=pc': lenovo});
    });

    test('a lookup already running is not repeated', () async {
      repo.gate = Completer<void>();
      final first = service().lookup(['v=pc']);
      await pumpEventQueue();
      final second = service().lookup(['v=pc']);
      await pumpEventQueue();
      repo.gate!.complete();
      await Future.wait([first, second]);
      expect(repo.batches, hasLength(1));
    });

    test('the switch turned off asks nothing and hides cached answers', () async {
      await store.cacheCommunity({'v=pc': lenovo}, DateTime.now());
      expect(await shown(), {'v=pc': lenovo});
      await switchOff();
      container.invalidate(deviceRecognitionProvider);
      expect(await shown(), isEmpty);
      await service().lookup(['v=tv']);
      expect(repo.batches, isEmpty);
    });
  });

  group('scan controller', () {
    final pc = DiscoveredDevice(
      ip: '10.42.0.9',
      vendor: 'LCFC(Hefei) Electronics Technology co., ltd',
      ttl: 128,
      sources: const {DiscoverySource.icmp},
    );
    final fingerprint = Fingerprint.of(pc)!;
    ScanController ctrl() => container.read(scanControllerProvider.notifier);

    Future<void> runScan() async {
      final running = ctrl().scan();
      await pumpEventQueue();
      bridge.devices!.add(pc);
      await pumpEventQueue();
      await bridge.finish(count: 1);
      await running;
      await pumpEventQueue();
    }

    test('a finished scan looks its devices up', () async {
      repo.answers[fingerprint] = lenovo;
      await runScan();
      expect(repo.batches, [
        [fingerprint],
      ]);
      expect(await shown(), {fingerprint: lenovo});
    });

    test('a finished scan with the switch off looks nothing up', () async {
      await switchOff();
      await runScan();
      expect(repo.batches, isEmpty);
    });

    test('saving and resetting a label votes', () async {
      await signIn();
      await runScan();
      await ctrl().setLabel(pc.ip, lenovo);
      await ctrl().setLabel(pc.ip, const DeviceLabel());
      await pumpEventQueue();
      expect(repo.votes, [(fingerprint, lenovo), (fingerprint, const DeviceLabel())]);
    });

    test('clearing the inventory drops the cached answers', () async {
      repo.answers[fingerprint] = lenovo;
      await runScan();
      await ctrl().clearInventory();
      expect(await shown(), isEmpty);
      expect(await store.communityAskedSince(DateTime(2000)), isEmpty);
    });
  });
}
