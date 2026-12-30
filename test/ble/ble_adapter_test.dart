import 'package:flutter_test/flutter_test.dart';
import 'package:meshcore_open/ble/ble_models.dart';
import 'package:meshcore_open/ble/ble_radio.dart';
import 'package:meshcore_open/connector/meshcore_uuids.dart';

import '../helpers/fake_ble_radio.dart';

void main() {
  group('bleUuidEquals', () {
    test('matches 128-bit UUIDs regardless of case', () {
      expect(
        bleUuidEquals(
          MeshCoreUuids.service,
          MeshCoreUuids.service.toUpperCase(),
        ),
        isTrue,
      );
    });

    test('expands a 16-bit UUID to the Bluetooth base UUID', () {
      expect(
        canonicalBleUuid('180a'),
        '0000180a-0000-1000-8000-00805f9b34fb',
      );
    });
  });

  group('FakeBleRadio', () {
    late FakeBleRadio radio;

    setUp(() {
      radio = FakeBleRadio.native();
      BleRadio.instance = radio;
    });

    test('scan reports the fake radio and stops after the timeout', () async {
      final results = <List<MeshBleScanResult>>[];
      final sub = radio.scanResults.listen(results.add);
      await radio.startScan(
        withServices: [MeshCoreUuids.service],
        timeout: const Duration(milliseconds: 20),
      );
      expect(radio.isScanningNow, isTrue);
      expect(results, isNotEmpty);
      expect(results.last.single.device.remoteId.str, radio.deviceId);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(radio.isScanningNow, isFalse);
      await sub.cancel();
    });

    test('connect discovers NUS characteristics and can write', () async {
      await radio.device.connect(timeout: const Duration(seconds: 1));
      expect(radio.device.isConnected, isTrue);
      final services = await radio.device.discoverServices();
      expect(
        services.any((s) => bleUuidEquals(s.uuid, MeshCoreUuids.service)),
        isTrue,
      );
      final uart = services.firstWhere(
        (s) => bleUuidEquals(s.uuid, MeshCoreUuids.service),
      );
      final rx = uart.characteristics.firstWhere(
        (c) => bleUuidEquals(c.uuid, MeshCoreUuids.rxCharacteristic),
      );
      expect(rx.properties.writeWithoutResponse, isTrue);
      await rx.write(const [1, 2, 3], withoutResponse: true);
      await radio.device.disconnect();
      expect(radio.device.isConnected, isFalse);
    });

    test('requestMtu is a no-op style success on the fake', () async {
      await radio.device.connect();
      expect(await radio.device.requestMtu(185), 185);
    });
  });
}
