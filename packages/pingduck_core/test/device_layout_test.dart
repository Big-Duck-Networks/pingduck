// Pure Dart checks of the hand-maintained FFI mirror; no native library needed.
import 'dart:ffi';

import 'package:flutter_test/flutter_test.dart';
import 'package:pingduck_core/pingduck_core.dart';
import 'package:pingduck_core/src/bindings.g.dart';

void main() {
  test('pd_device matches the C layout (core 0.3)', () {
    // core/src/core.cpp static_asserts the same size; the Rust mirror checks it too.
    expect(sizeOf<pd_device>(), 1744);
  });

  test('parseTxt reads the core format, first value wins, junk is skipped', () {
    expect(PdDevice.parseTxt(''), isEmpty);
    expect(
      PdDevice.parseTxt('md=Mac14,2;osxvers=23;md=other;junk;=x;e='),
      {'md': 'Mac14,2', 'osxvers': '23'},
    );
  });
}
