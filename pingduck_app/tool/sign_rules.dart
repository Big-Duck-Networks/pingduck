// Keys and signatures for recognition rule packs (lib/features/recognition/
// rule_pack_updater.dart checks them). Run from pingduck_app:
//
//   dart run tool/sign_rules.dart --keygen
//       A new Ed25519 pair: the seed for the RECOGNITION_SIGNING_KEY secret
//       and the public key for rulePackPublicKey in the app.
//
//   dart run tool/sign_rules.dart --sign assets/recognition/rules.json
//       Checks that the pack parses, signs it with the seed in
//       RECOGNITION_SIGNING_KEY and writes <path>.sig.

import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:pingduck_app/features/recognition/rule_pack.dart';

const _usage = 'usage: dart run tool/sign_rules.dart --keygen | --sign <path>';

/// A new pair, both halves base64 of 32 bytes.
Future<({String seed, String publicKey})> generateKey() async {
  final pair = await Ed25519().newKeyPair();
  return (
    seed: base64Encode(await pair.extractPrivateKeyBytes()),
    publicKey: base64Encode((await pair.extractPublicKey()).bytes),
  );
}

/// Signs [bytes], a rule pack, with [seed] (base64). Throws [FormatException]
/// for a key or a pack the app would not accept.
Future<({String signature, String publicKey, int version})> signPack(List<int> bytes, String seed) async {
  final List<int> key;
  try {
    key = base64Decode(seed.trim());
  } on FormatException {
    // The decoder's own message would print the secret.
    throw const FormatException('the signing key is not base64');
  }
  if (key.length != 32) throw const FormatException('the signing key must be 32 bytes');
  if (bytes.length > RulePack.maxBytes) throw const FormatException('rule pack too large');
  final pack = RulePack.parse(utf8.decode(bytes));
  final pair = await Ed25519().newKeyPairFromSeed(key);
  final signature = await Ed25519().sign(bytes, keyPair: pair);
  return (
    signature: base64Encode(signature.bytes),
    publicKey: base64Encode((await pair.extractPublicKey()).bytes),
    version: pack.version,
  );
}

Future<void> main(List<String> args) async {
  switch (args) {
    case ['--keygen']:
      final key = await generateKey();
      stdout.writeln('RECOGNITION_SIGNING_KEY (GitHub secret; keep a backup, never commit): ${key.seed}');
      stdout.writeln('Public key (rulePackPublicKey in rule_pack_updater.dart): ${key.publicKey}');
    case ['--sign', final path]:
      final seed = Platform.environment['RECOGNITION_SIGNING_KEY'] ?? '';
      if (seed.isEmpty) {
        stderr.writeln('RECOGNITION_SIGNING_KEY is not set');
        exitCode = 1;
        return;
      }
      try {
        final signed = await signPack(File(path).readAsBytesSync(), seed);
        File('$path.sig').writeAsStringSync('${signed.signature}\n');
        stdout.writeln('Signed version ${signed.version} to $path.sig');
        stdout.writeln('Public key: ${signed.publicKey}');
      } on Exception catch (e) {
        stderr.writeln('not signed: $e');
        exitCode = 1;
      }
    default:
      stderr.writeln(_usage);
      exitCode = 64;
  }
}
