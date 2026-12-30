import 'ble_models.dart';
import 'universal_ble_radio.dart';

/// Central BLE access for MeshCore Open.
///
/// Production uses [UniversalBleRadio]. Tests replace [instance] with a fake.
abstract class BleRadio {
  static BleRadio? _instance;

  static BleRadio get instance => _instance ??= UniversalBleRadio();

  static set instance(BleRadio value) => _instance = value;

  Future<bool> isSupported();

  Stream<MeshBleAdapterState> get adapterState;

  Future<MeshBleAdapterState> currentAdapterState();

  Future<void> turnOn();

  bool get isScanningNow;

  /// Replays the current scanning flag, then later changes.
  Stream<bool> get isScanning;

  /// Accumulated results of the current scan, including earlier packets.
  Stream<List<MeshBleScanResult>> get scanResults;

  /// Results of the current scan only (previous scans are left out).
  Stream<List<MeshBleScanResult>> get onScanResults;

  Object? get lastScanError;

  Stream<Object> get scanErrors;

  Future<void> startScan({
    required List<String> withServices,
    Duration? timeout,
    bool lowLatency = false,
  });

  Future<void> stopScan();

  Future<List<MeshBleDevice>> systemDevices(List<String> withServices);

  MeshBleDevice deviceFromId(String id, {String platformName = ''});

  Future<void> requestPermissions();
}
