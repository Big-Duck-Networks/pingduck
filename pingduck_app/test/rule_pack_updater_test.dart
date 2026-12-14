import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_app/features/recognition/rule_pack.dart';
import 'package:pingduck_app/features/recognition/rule_pack_updater.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tool/sign_rules.dart';

/// A valid pack of [version] that names Acme's devices after it.
List<int> packBytes(int version, {Map<String, Object?> extra = const {}}) => utf8.encode(
  jsonEncode({
    'schema': 1,
    'version': version,
    'tables': {
      'brand': [
        {'name': 'Acme v$version', 'pattern': '^acme'},
      ],
      ...extra,
    },
  }),
);

/// Stands in for the public bucket: serves [pack] and [signature], honouring
/// If-None-Match, and records what was asked.
class FakeBucket {
  List<int> pack = [];
  List<int> signature = [];
  String etag = '"a"';
  int? packStatus;
  int? signatureStatus;
  Object? error;
  final requests = <({String url, String? etag})>[];

  Future<RulePackResponse> fetch(Uri url, {String? etag, required int maxBytes}) async {
    requests.add((url: '$url', etag: etag));
    if (error != null) throw error!;
    final isSignature = url.path.endsWith('.sig');
    final forced = isSignature ? signatureStatus : packStatus;
    if (forced != null) return (status: forced, body: <int>[], etag: null);
    if (!isSignature && etag == this.etag) return (status: 304, body: <int>[], etag: this.etag);
    return (status: 200, body: isSignature ? signature : pack, etag: isSignature ? null : this.etag);
  }
}

void main() {
  late ({String seed, String publicKey}) key;
  late Directory dir;
  late FakeBucket bucket;
  late DateTime clock;
  late RulePack original;
  late RulePack bundled;
  var updates = 0;

  setUpAll(() async => key = await generateKey());

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('rules');
    bucket = FakeBucket();
    clock = DateTime(2026, 12, 14, 9);
    original = RulePack.active;
    bundled = RulePack.active = RulePack.parse(utf8.decode(packBytes(2)));
    updates = 0;
  });

  tearDown(() async {
    RulePack.active = original;
    await dir.delete(recursive: true);
  });

  RulePackUpdater updater({String? publicKey, void Function()? onUpdate}) => RulePackUpdater(
    publicKey: publicKey ?? key.publicKey,
    baseUrl: 'https://example.supabase.co',
    fetch: bucket.fetch,
    directory: () async => dir,
    now: () => clock,
    onUpdate: onUpdate ?? () => updates++,
  );

  Future<List<int>> sign(List<int> bytes, {String? seed}) async =>
      utf8.encode('${(await signPack(bytes, seed ?? key.seed)).signature}\n');

  Future<void> publish(int version) async {
    bucket
      ..pack = packBytes(version)
      ..signature = await sign(packBytes(version))
      ..etag = '"v$version"';
  }

  File packFile() => File('${dir.path}/rules_v1.json');
  File signatureFile() => File('${dir.path}/rules_v1.json.sig');

  Future<void> store(List<int> pack, List<int> signature) async {
    await packFile().writeAsBytes(pack);
    await signatureFile().writeAsBytes(signature);
  }

  void nextDay() => clock = clock.add(const Duration(hours: 24));

  void expectUntouched() {
    expect(RulePack.active, same(bundled));
    expect(updates, 0);
  }

  test('the key compiled into the app is unset or 32 bytes', () {
    expect(rulePackPublicKey.isEmpty || base64Decode(rulePackPublicKey).length == 32, isTrue);
  });

  test('without a public key nothing is read or requested', () async {
    await store(packBytes(9), await sign(packBytes(9)));
    await publish(9);
    final off = updater(publicKey: '');
    await off.loadCached();
    await off.maybeUpdate();
    expect(bucket.requests, isEmpty);
    expectUntouched();
  });

  group('download', () {
    test('a newer, well signed pack is stored and used', () async {
      await publish(3);
      await updater().maybeUpdate();

      expect(RulePack.active.version, 3);
      expect(RulePack.active.brandOf('acme'), 'Acme v3');
      expect(updates, 1);
      expect(packFile().readAsBytesSync(), bucket.pack);
      expect(signatureFile().readAsBytesSync(), bucket.signature);
      expect(bucket.requests.map((r) => r.url), [
        'https://example.supabase.co/storage/v1/object/public/recognition/rules/v1/latest.json',
        'https://example.supabase.co/storage/v1/object/public/recognition/rules/v1/latest.json.sig',
      ]);
    });

    test('a later download replaces the stored pack', () async {
      await publish(3);
      await updater().maybeUpdate();
      await publish(4);
      nextDay();
      await updater().maybeUpdate();

      expect(RulePack.active.version, 4);
      expect(packFile().readAsBytesSync(), bucket.pack);
      expect(signatureFile().readAsBytesSync(), bucket.signature);
    });

    Future<void> refused() async {
      await updater().maybeUpdate();
      expectUntouched();
      expect(packFile().existsSync(), isFalse);
      expect(signatureFile().existsSync(), isFalse);
      // No ETag was kept, so tomorrow downloads it again.
      nextDay();
      bucket.requests.clear();
      await updater().maybeUpdate();
      expect(bucket.requests.first.etag, isNull);
    }

    test('a tampered pack is refused', () async {
      await publish(3);
      bucket.pack = utf8.encode(utf8.decode(bucket.pack).replaceFirst('Acme', 'Evil'));
      await refused();
    });

    test('a pack signed with another key is refused', () async {
      await publish(3);
      bucket.signature = await sign(bucket.pack, seed: (await generateKey()).seed);
      await refused();
    });

    test('a malformed signature is refused', () async {
      await publish(3);
      for (final bad in [
        <int>[],
        utf8.encode('not base64!'),
        utf8.encode(base64Encode([1, 2, 3])),
        utf8.encode(base64Encode(List.filled(64, 0))),
        [0xff, 0xfe, 0x00],
      ]) {
        bucket.signature = bad;
        await updater().maybeUpdate();
        expectUntouched();
        expect(packFile().existsSync(), isFalse);
        nextDay();
      }
    });

    test('a well signed pack the parser refuses is not used', () async {
      // Signed directly: the tool itself would not sign it.
      final bad = packBytes(3, extra: {'ports': <Object?>[]});
      expect(() => signPack(bad, key.seed), throwsFormatException);
      bucket
        ..pack = bad
        ..signature = await _rawSign(bad, key.seed);
      await refused();
    });

    test('only a higher version is used', () async {
      for (final version in [1, 2]) {
        await publish(version);
        await updater().maybeUpdate();
        expectUntouched();
        expect(packFile().existsSync(), isFalse);
        nextDay();
      }
      // It was checked and is not newer, so it need not be sent again.
      bucket.requests.clear();
      await updater().maybeUpdate();
      expect(bucket.requests, [(url: '${updater().packUrl}', etag: '"v2"')]);
    });

    test('a failed download leaves the pack in use alone', () async {
      await publish(3);
      await updater().maybeUpdate();
      final used = RulePack.active;
      final stored = packFile().readAsBytesSync();
      updates = 0;
      await publish(4);

      final failures = <void Function()>[
        () => bucket.error = const SocketException('offline'),
        () => bucket.error = TimeoutException('slow'),
        () => bucket.packStatus = 400,
        () => bucket.packStatus = 500,
        () => bucket.signatureStatus = 404,
        () => bucket.pack = List.filled(RulePack.maxBytes + 1, 32),
      ];
      for (final fail in failures) {
        await publish(4);
        bucket
          ..error = null
          ..packStatus = null
          ..signatureStatus = null;
        fail();
        nextDay();
        await updater().maybeUpdate();
        expect(RulePack.active, same(used));
        expect(updates, 0);
        expect(packFile().readAsBytesSync(), stored);
      }
    });
  });

  group('how often', () {
    test('at most once in 24 hours', () async {
      await publish(3);
      await updater().maybeUpdate();
      expect(bucket.requests, hasLength(2));

      await publish(4);
      clock = clock.add(const Duration(hours: 23, minutes: 59));
      await updater().maybeUpdate();
      expect(bucket.requests, hasLength(2));
      expect(RulePack.active.version, 3);

      clock = clock.add(const Duration(minutes: 1));
      await updater().maybeUpdate();
      expect(RulePack.active.version, 4);
    });

    test('a failed check counts too', () async {
      bucket.error = const SocketException('offline');
      await updater().maybeUpdate();
      await updater().maybeUpdate();
      expect(bucket.requests, hasLength(1));
    });

    test('a clock set back does not block checks', () async {
      await publish(3);
      await updater().maybeUpdate();
      clock = clock.subtract(const Duration(days: 30));
      await publish(4);
      await updater().maybeUpdate();
      expect(RulePack.active.version, 4);
    });

    test('calls during a check share it', () async {
      await publish(3);
      final u = updater();
      await Future.wait([u.maybeUpdate(), u.maybeUpdate()]);
      expect(bucket.requests, hasLength(2));
      expect(updates, 1);
    });

    test('an unchanged pack is answered with 304 and counts as checked', () async {
      await publish(3);
      await updater().maybeUpdate();
      nextDay();
      bucket.requests.clear();
      await updater().maybeUpdate();
      expect(bucket.requests, [(url: '${updater().packUrl}', etag: '"v3"')]);
      expect(updates, 1);

      await updater().maybeUpdate();
      expect(bucket.requests, hasLength(1));
    });

    test('the ETag is not sent once the stored pack is gone', () async {
      await publish(3);
      await updater().maybeUpdate();
      await packFile().delete();
      RulePack.active = bundled; // as after a restart
      nextDay();
      bucket.requests.clear();
      await updater().maybeUpdate();
      expect(bucket.requests.first.etag, isNull);
      expect(RulePack.active.version, 3);
    });
  });

  group('at start', () {
    test('a newer stored pack replaces the bundled one', () async {
      await store(packBytes(5), await sign(packBytes(5)));
      await updater().loadCached();
      expect(RulePack.active.version, 5);
      expect(updates, 1);
      expect(bucket.requests, isEmpty);
    });

    test('an app update with newer bundled rules wins over the stored pack', () async {
      for (final version in [1, 2]) {
        await store(packBytes(version), await sign(packBytes(version)));
        await updater().loadCached();
        expectUntouched();
      }
    });

    test('with nothing stored the bundled pack stays', () async {
      await updater().loadCached();
      expectUntouched();
    });

    test('a corrupt store falls back to the bundled pack', () async {
      final good = packBytes(5);
      final signature = await sign(good);
      for (final (pack, sig) in [
        (good.sublist(0, 20), signature),
        (good, utf8.encode('garbage')),
        (packBytes(6), signature),
        (good, await sign(good, seed: (await generateKey()).seed)),
        (List.filled(RulePack.maxBytes + 1, 32), signature),
      ]) {
        await store(pack, sig);
        await updater().loadCached();
        expectUntouched();
      }
      await signatureFile().delete();
      await packFile().writeAsBytes(good);
      await updater().loadCached();
      expectUntouched();
    });

    test('a directory that cannot be found is ignored', () async {
      await RulePackUpdater(
        publicKey: key.publicKey,
        directory: () async => throw const FileSystemException('none'),
      ).loadCached();
      expectUntouched();
    });
  });

  test('widgets watching rulePackProvider hear about a new pack', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final seen = <int>[];
    container.listen(rulePackProvider, (_, pack) => seen.add(pack.version), fireImmediately: true);
    await publish(3);
    await updater(onUpdate: () => container.read(rulePackProvider.notifier).refresh()).maybeUpdate();
    await container.pump();
    expect(seen, [2, 3]);
  });

  group('signing tool', () {
    test('never repeats a bad key in its error', () async {
      for (final seed in [
        's3cret-not-base64!',
        base64Encode([1, 2, 3]),
      ]) {
        await expectLater(
          signPack(packBytes(3), seed),
          throwsA(isA<FormatException>().having((e) => '$e', 'message', isNot(contains(seed)))),
        );
      }
    });

    test('reports the public key that matches the seed', () async {
      final signed = await signPack(packBytes(3), key.seed);
      expect(signed.publicKey, key.publicKey);
      expect(signed.version, 3);
    });
  });

  test('httpFetch sends If-None-Match, reads the ETag and caps the size', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      final response = request.response..headers.set(HttpHeaders.etagHeader, '"x"');
      if (request.headers.value(HttpHeaders.ifNoneMatchHeader) == '"x"') {
        response.statusCode = HttpStatus.notModified;
      } else {
        response.write('0123456789');
      }
      response.close();
    });
    final url = Uri.parse('http://127.0.0.1:${server.port}/latest.json');

    final first = await RulePackUpdater.httpFetch(url, maxBytes: 10);
    expect((first.status, utf8.decode(first.body), first.etag), (200, '0123456789', '"x"'));
    final again = await RulePackUpdater.httpFetch(url, etag: '"x"', maxBytes: 10);
    expect(again.status, 304);
    expect(again.body, isEmpty);
    await expectLater(RulePackUpdater.httpFetch(url, maxBytes: 9), throwsFormatException);
  });
}

/// A signature over any bytes, without the tool's checks.
Future<List<int>> _rawSign(List<int> bytes, String seed) async {
  final pair = await Ed25519().newKeyPairFromSeed(base64Decode(seed));
  return utf8.encode(base64Encode((await Ed25519().sign(bytes, keyPair: pair)).bytes));
}
