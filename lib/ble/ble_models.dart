import 'dart:async';
import 'dart:typed_data';

/// Platform-independent BLE types used by the MeshCore connector and scanner.
///
/// These wrap [universal_ble] so the rest of the app does not import a
/// particular plugin. Device IDs keep the form the plugin emits: lower-case
/// on native platforms, and the opaque browser token on web.

class BleRemoteId {
  final String str;

  const BleRemoteId(this.str);

  @override
  String toString() => str;

  @override
  bool operator ==(Object other) => other is BleRemoteId && other.str == str;

  @override
  int get hashCode => str.hashCode;
}

enum MeshBleAdapterState {
  unknown,
  unavailable,
  unauthorized,
  turningOn,
  on,
  turningOff,
  off,
}

enum MeshBleConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
}

class MeshBleAdvertisementData {
  final String advName;
  final bool connectable;
  final List<String> serviceUuids;

  const MeshBleAdvertisementData({
    required this.advName,
    this.connectable = true,
    this.serviceUuids = const [],
  });
}

class MeshBleScanResult {
  final MeshBleDevice device;
  final MeshBleAdvertisementData advertisementData;
  final int rssi;
  final DateTime timeStamp;

  const MeshBleScanResult({
    required this.device,
    required this.advertisementData,
    required this.rssi,
    required this.timeStamp,
  });
}

class MeshBleCharacteristicProperties {
  final bool write;
  final bool writeWithoutResponse;
  final bool notify;
  final bool indicate;
  final bool read;

  const MeshBleCharacteristicProperties({
    this.write = false,
    this.writeWithoutResponse = false,
    this.notify = false,
    this.indicate = false,
    this.read = false,
  });
}

/// One GATT characteristic on a connected radio.
abstract class MeshBleCharacteristic {
  String get uuid;
  String get serviceUuid;
  MeshBleCharacteristicProperties get properties;

  Future<void> write(List<int> value, {bool withoutResponse = false});

  Future<void> setNotifyValue(bool enable);

  Stream<List<int>> get onValueReceived;
}

class MeshBleService {
  final String uuid;
  final List<MeshBleCharacteristic> characteristics;

  const MeshBleService({required this.uuid, required this.characteristics});
}

/// A radio the scanner can list and the connector can open.
abstract class MeshBleDevice {
  BleRemoteId get remoteId;
  String get platformName;
  String get advName;
  bool get isConnected;

  Stream<MeshBleConnectionState> get connectionState;

  Future<void> connect({Duration? timeout});

  Future<void> disconnect();

  Future<int> requestMtu(int mtu);

  Future<int> readRssi();

  Future<List<MeshBleService>> discoverServices();

  Future<bool?> isPaired();
}

/// Compares BLE UUIDs in 16-bit, 32-bit or 128-bit form, ignoring case.
bool bleUuidEquals(String a, String b) =>
    canonicalBleUuid(a) == canonicalBleUuid(b);

String canonicalBleUuid(String uuid) {
  final hex = uuid.toLowerCase().replaceAll('-', '');
  if (hex.length == 4) {
    return '0000$hex-0000-1000-8000-00805f9b34fb';
  }
  if (hex.length == 8) {
    return '$hex-0000-1000-8000-00805f9b34fb';
  }
  if (hex.length == 32) {
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
  return uuid.toLowerCase();
}

Uint8List bleBytes(List<int> value) =>
    value is Uint8List ? value : Uint8List.fromList(value);
