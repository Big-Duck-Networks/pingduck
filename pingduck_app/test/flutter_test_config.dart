import 'dart:async';
import 'dart:io';

import 'package:pingduck_app/features/recognition/rule_pack.dart';

/// Runs before every test file: loads the bundled recognition rules, as
/// main() does, so tests see the same recognition as the app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  RulePack.active = RulePack.parse(File(RulePack.bundledAsset).readAsStringSync());
  await testMain();
}
