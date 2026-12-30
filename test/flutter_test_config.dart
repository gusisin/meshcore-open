import 'dart:async';

import 'package:meshcore_open/ble/ble_radio.dart';

import 'helpers/fake_ble_radio.dart';

/// Keep widget tests off the real universal_ble plugin. Individual tests may
/// replace [BleRadio.instance] with a more specific fake.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BleRadio.instance = FakeBleRadio.native();
  await testMain();
}
