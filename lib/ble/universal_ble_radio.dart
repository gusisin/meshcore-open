import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:universal_ble/universal_ble.dart';

import '../utils/platform_info.dart';
import 'ble_models.dart';
import 'ble_radio.dart';

/// [BleRadio] over the public universal_ble API.
class UniversalBleRadio extends BleRadio {
  UniversalBleRadio();

  bool _bound = false;

  void _bind() {
    if (_bound) return;
    _bound = true;
    UniversalBle.onAvailabilityChange = _onAvailability;
    UniversalBle.onScanResult = _onScanResult;
    UniversalBle.onConnectionChange = _onConnectionChange;
    UniversalBle.onValueChange = _onValueChange;
  }

  final _adapterController = StreamController<MeshBleAdapterState>.broadcast();
  final _scanningController = StreamController<bool>.broadcast();
  final _scanResultsController =
      StreamController<List<MeshBleScanResult>>.broadcast();
  final _onScanResultsController =
      StreamController<List<MeshBleScanResult>>.broadcast();
  final _scanErrorController = StreamController<Object>.broadcast();

  final Map<String, _UniversalBleDevice> _devices = {};
  final Map<String, MeshBleScanResult> _results = {};
  final Map<String, MeshBleScanResult> _currentScanResults = {};
  final Map<String, List<_UniversalBleCharacteristic>> _characteristics = {};

  bool _scanning = false;
  Timer? _scanTimeout;
  Object? _lastScanError;
  MeshBleAdapterState _adapterState = MeshBleAdapterState.unknown;

  @override
  Object? get lastScanError => _lastScanError;

  @override
  Stream<Object> get scanErrors => _scanErrorController.stream;

  @override
  bool get isScanningNow => _scanning;

  @override
  Stream<bool> get isScanning async* {
    yield _scanning;
    yield* _scanningController.stream;
  }

  @override
  Stream<List<MeshBleScanResult>> get scanResults =>
      _scanResultsController.stream;

  @override
  Stream<List<MeshBleScanResult>> get onScanResults =>
      _onScanResultsController.stream;

  @override
  Stream<MeshBleAdapterState> get adapterState async* {
    yield await currentAdapterState();
    yield* _adapterController.stream;
  }

  @override
  Future<bool> isSupported() async {
    _bind();
    try {
      if (PlatformInfo.isWeb) {
        try {
          await UniversalBle.getBluetoothAvailabilityState();
          return true;
        } on WebBluetoothGloballyDisabled {
          return false;
        } on UniversalBleException catch (error) {
          if (error.code ==
                  UniversalBleErrorCode.webBluetoothGloballyDisabled ||
              error.code == UniversalBleErrorCode.bluetoothNotAvailable) {
            return false;
          }
          // Web has no availability query. A missing query is not the same as
          // Bluetooth being switched off.
          return true;
        }
      }
      final state = await UniversalBle.getBluetoothAvailabilityState();
      return state != AvailabilityState.unsupported;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<MeshBleAdapterState> currentAdapterState() async {
    _bind();
    try {
      if (PlatformInfo.isWeb) {
        _adapterState = MeshBleAdapterState.on;
        return _adapterState;
      }
      _adapterState = _mapAvailability(
        await UniversalBle.getBluetoothAvailabilityState(),
      );
      return _adapterState;
    } catch (_) {
      return _adapterState;
    }
  }

  @override
  Future<void> turnOn() async {
    _bind();
    try {
      await UniversalBle.enableBluetooth();
    } catch (_) {
      // Enabling the adapter is best-effort; the scanner still shows the
      // off banner when the platform refuses.
    }
  }

  @override
  Future<void> requestPermissions() {
    _bind();
    return UniversalBle.requestPermissions(withAndroidFineLocation: false);
  }

  @override
  Future<void> startScan({
    required List<String> withServices,
    Duration? timeout,
    bool lowLatency = false,
  }) async {
    _bind();
    _lastScanError = null;
    _currentScanResults.clear();
    _scanTimeout?.cancel();

    if (PlatformInfo.isWeb) {
      try {
        final picked = await UniversalBle.requestDevice(
          scanFilter: ScanFilter(withServices: withServices),
        );
        _ingestDevice(picked);
      } catch (error) {
        _lastScanError = error;
        _scanErrorController.add(error);
        _scanResultsController.addError(error);
        _onScanResultsController.addError(error);
        rethrow;
      }
      return;
    }

    _setScanning(true);
    try {
      await UniversalBle.startScan(
        scanFilter: ScanFilter(withServices: withServices),
        platformConfig: PlatformConfig(
          android: AndroidOptions(
            scanMode: lowLatency
                ? AndroidScanMode.lowLatency
                : AndroidScanMode.balanced,
            requestLocationPermission: true,
            // MeshCore radios (ESP32 / nRF52) advertise with legacy PDUs.
            legacy: true,
          ),
          web: WebOptions(optionalServices: withServices),
        ),
      );
    } catch (error) {
      _setScanning(false);
      _lastScanError = error;
      _scanErrorController.add(error);
      _scanResultsController.addError(error);
      rethrow;
    }

    if (timeout != null) {
      _scanTimeout = Timer(timeout, () {
        unawaited(stopScan());
      });
    }
  }

  @override
  Future<void> stopScan() async {
    _bind();
    _scanTimeout?.cancel();
    _scanTimeout = null;
    if (PlatformInfo.isWeb) {
      _setScanning(false);
      return;
    }
    try {
      if (_scanning || await UniversalBle.isScanning()) {
        await UniversalBle.stopScan();
      }
    } catch (_) {
      // Stopping an idle scan is ignored; some stacks throw.
    }
    _setScanning(false);
  }

  @override
  Future<List<MeshBleDevice>> systemDevices(List<String> withServices) async {
    _bind();
    try {
      final devices = await UniversalBle.getSystemDevices(
        withServices: withServices,
      );
      return [
        for (final device in devices) _deviceFor(device.deviceId, device.name),
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  MeshBleDevice deviceFromId(String id, {String platformName = ''}) {
    _bind();
    return _deviceFor(id, platformName);
  }

  void _onAvailability(AvailabilityState state) {
    _adapterState = _mapAvailability(state);
    _adapterController.add(_adapterState);
  }

  void _onScanResult(BleDevice bleDevice) {
    _ingestDevice(bleDevice);
  }

  void _onConnectionChange(BleConnectionChange change) {
    final device = _devices[_deviceKey(change.deviceId)];
    device?._applyConnection(change.isConnected);
  }

  void _onValueChange(BleCharacteristicValue value) {
    final list = _characteristics[_deviceKey(value.deviceId)];
    if (list == null) return;
    for (final characteristic in list) {
      if (!bleUuidEquals(characteristic.uuid, value.characteristicId)) {
        continue;
      }
      if (value.serviceId != null &&
          !bleUuidEquals(characteristic.serviceUuid, value.serviceId!)) {
        continue;
      }
      characteristic._emit(value.value);
    }
  }

  void _ingestDevice(BleDevice bleDevice) {
    final id = bleDevice.deviceId;
    final device = _deviceFor(id, bleDevice.name);
    if (bleDevice.name != null && bleDevice.name!.trim().isNotEmpty) {
      device._platformName = bleDevice.name!.trim();
      device._advName = bleDevice.name!.trim();
    }
    final result = MeshBleScanResult(
      device: device,
      advertisementData: MeshBleAdvertisementData(
        advName: device.advName,
        connectable: bleDevice.connectable ?? true,
        serviceUuids: bleDevice.services,
      ),
      rssi: bleDevice.rssi ?? 0,
      timeStamp: DateTime.now(),
    );
    _results[_deviceKey(id)] = result;
    _currentScanResults[_deviceKey(id)] = result;
    _scanResultsController.add(_results.values.toList(growable: false));
    _onScanResultsController.add(
      _currentScanResults.values.toList(growable: false),
    );
  }

  _UniversalBleDevice _deviceFor(String id, String? name) {
    final key = _deviceKey(id);
    return _devices.putIfAbsent(
      key,
      () => _UniversalBleDevice(this, key, platformName: name ?? ''),
    );
  }

  String _deviceKey(String id) => UniversalBle.canonicalDeviceId(id);

  void _registerCharacteristics(
    String deviceId,
    List<_UniversalBleCharacteristic> characteristics,
  ) {
    _characteristics[_deviceKey(deviceId)] = characteristics;
  }

  void _setScanning(bool scanning) {
    if (_scanning == scanning) return;
    _scanning = scanning;
    _scanningController.add(scanning);
  }

  MeshBleAdapterState _mapAvailability(AvailabilityState state) {
    return switch (state) {
      AvailabilityState.poweredOn => MeshBleAdapterState.on,
      AvailabilityState.poweredOff => MeshBleAdapterState.off,
      AvailabilityState.unauthorized => MeshBleAdapterState.unauthorized,
      AvailabilityState.unsupported => MeshBleAdapterState.unavailable,
      AvailabilityState.resetting => MeshBleAdapterState.turningOn,
      AvailabilityState.unknown => MeshBleAdapterState.unknown,
    };
  }
}

class _UniversalBleDevice implements MeshBleDevice {
  _UniversalBleDevice(this._radio, String id, {String platformName = ''})
    : remoteId = BleRemoteId(id),
      _platformName = platformName,
      _advName = platformName;

  final UniversalBleRadio _radio;

  @override
  final BleRemoteId remoteId;

  String _platformName;
  String _advName;
  bool _connected = false;
  final _connectionController =
      StreamController<MeshBleConnectionState>.broadcast();

  @override
  String get platformName => _platformName;

  @override
  String get advName => _advName;

  @override
  bool get isConnected => _connected;

  @override
  Stream<MeshBleConnectionState> get connectionState =>
      _connectionController.stream;

  void _applyConnection(bool connected) {
    _connected = connected;
    _connectionController.add(
      connected
          ? MeshBleConnectionState.connected
          : MeshBleConnectionState.disconnected,
    );
  }

  @override
  Future<void> connect({Duration? timeout}) async {
    _connectionController.add(MeshBleConnectionState.connecting);
    try {
      await UniversalBle.connect(
        remoteId.str,
        timeout: timeout,
        autoConnect: false,
      );
      _applyConnection(true);
    } catch (error) {
      _applyConnection(false);
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    _connectionController.add(MeshBleConnectionState.disconnecting);
    try {
      await UniversalBle.disconnect(remoteId.str);
    } finally {
      _applyConnection(false);
    }
  }

  @override
  Future<int> requestMtu(int mtu) async {
    if (kIsWeb || PlatformInfo.isWeb) {
      // universal_ble has no requestMtu on Web; the browser negotiates it.
      return 23;
    }
    try {
      return await UniversalBle.requestMtu(remoteId.str, mtu);
    } on UniversalBleException catch (error) {
      if (error.code == UniversalBleErrorCode.notSupported) {
        return 23;
      }
      rethrow;
    }
  }

  @override
  Future<int> readRssi() => UniversalBle.readRssi(remoteId.str);

  @override
  Future<List<MeshBleService>> discoverServices() async {
    final services = await UniversalBle.discoverServices(remoteId.str);
    final mapped = <MeshBleService>[];
    final registered = <_UniversalBleCharacteristic>[];
    for (final service in services) {
      final characteristics = [
        for (final characteristic in service.characteristics)
          _UniversalBleCharacteristic(
            deviceId: remoteId.str,
            serviceUuid: canonicalBleUuid(service.uuid),
            characteristic: characteristic,
          ),
      ];
      registered.addAll(characteristics);
      mapped.add(
        MeshBleService(
          uuid: canonicalBleUuid(service.uuid),
          characteristics: characteristics,
        ),
      );
    }
    _radio._registerCharacteristics(remoteId.str, registered);
    return mapped;
  }

  @override
  Future<bool?> isPaired() async {
    try {
      return await UniversalBle.isPaired(remoteId.str);
    } catch (_) {
      return null;
    }
  }
}

class _UniversalBleCharacteristic implements MeshBleCharacteristic {
  _UniversalBleCharacteristic({
    required this.deviceId,
    required this.serviceUuid,
    required BleCharacteristic characteristic,
  }) : uuid = canonicalBleUuid(characteristic.uuid),
       properties = _mapProperties(characteristic.properties);

  final String deviceId;

  @override
  final String serviceUuid;

  @override
  final String uuid;

  @override
  final MeshBleCharacteristicProperties properties;

  final _valueController = StreamController<List<int>>.broadcast();

  @override
  Stream<List<int>> get onValueReceived => _valueController.stream;

  void _emit(List<int> value) => _valueController.add(value);

  @override
  Future<void> write(List<int> value, {bool withoutResponse = false}) {
    return UniversalBle.write(
      deviceId,
      serviceUuid,
      uuid,
      bleBytes(value),
      withoutResponse: withoutResponse,
    );
  }

  @override
  Future<void> setNotifyValue(bool enable) async {
    if (!enable) {
      await UniversalBle.unsubscribe(deviceId, serviceUuid, uuid);
      return;
    }
    if (properties.indicate && !properties.notify) {
      await UniversalBle.subscribeIndications(deviceId, serviceUuid, uuid);
    } else {
      await UniversalBle.subscribeNotifications(deviceId, serviceUuid, uuid);
    }
  }

  static MeshBleCharacteristicProperties _mapProperties(
    List<CharacteristicProperty> properties,
  ) {
    return MeshBleCharacteristicProperties(
      write: properties.contains(CharacteristicProperty.write),
      writeWithoutResponse: properties.contains(
        CharacteristicProperty.writeWithoutResponse,
      ),
      notify: properties.contains(CharacteristicProperty.notify),
      indicate: properties.contains(CharacteristicProperty.indicate),
      read: properties.contains(CharacteristicProperty.read),
    );
  }
}
