import 'dart:async';
import 'dart:typed_data';

import 'package:meshcore_open/ble/ble_models.dart';
import 'package:meshcore_open/ble/ble_radio.dart';
import 'package:meshcore_open/connector/meshcore_uuids.dart';
import 'package:meshcore_open/review_mode/review_radio.dart';

/// In-memory [BleRadio] for unit and widget tests.
class FakeBleRadio extends BleRadio {
  FakeBleRadio() : deviceId = 'aa:bb:cc:dd:ee:01', deviceName = 'MeshCore-HX01';

  bool supported = true;
  MeshBleAdapterState adapter = MeshBleAdapterState.on;
  Object? startScanError;
  Object? chooserError;
  Object? connectError;
  Object? notifyError;
  bool connectHangs = false;
  bool notifyHangs = false;
  bool dropAfterConnect = false;
  bool discoverHangs = false;
  bool emitScanDevice = true;
  Duration? disconnectDelay;
  Duration scanTimeout = const Duration(seconds: 10);

  int startScanCalls = 0;
  int connectCalls = 0;
  int disconnectCalls = 0;
  int notifyCalls = 0;
  bool linkUp = false;

  final String deviceId;
  final String deviceName;

  FakeBleRadio.web({
    this.deviceId = 'hXk3m9Qd2TzL7bWf0aN5cA==',
    this.deviceName = 'MeshCore-HX01',
  });

  FakeBleRadio.native({
    this.deviceId = 'aa:bb:cc:dd:ee:01',
    this.deviceName = 'MeshCore-HX01',
  });

  final _adapterController = StreamController<MeshBleAdapterState>.broadcast();
  final _scanningController = StreamController<bool>.broadcast();
  final _scanResultsController =
      StreamController<List<MeshBleScanResult>>.broadcast();
  final _onScanResultsController =
      StreamController<List<MeshBleScanResult>>.broadcast();
  final _scanErrorController = StreamController<Object>.broadcast();

  late final FakeBleDevice device = FakeBleDevice(this, deviceId, deviceName);
  Completer<void>? _pendingConnect;
  Completer<void>? _pendingDiscovery;
  Timer? _scanTimer;
  bool _scanning = false;
  ReviewRadio? _radio;
  final _scanResults = <MeshBleScanResult>[];

  void reset() {
    supported = true;
    adapter = MeshBleAdapterState.on;
    startScanError = null;
    chooserError = null;
    connectError = null;
    notifyError = null;
    connectHangs = false;
    notifyHangs = false;
    dropAfterConnect = false;
    discoverHangs = false;
    emitScanDevice = true;
    disconnectDelay = null;
    startScanCalls = connectCalls = disconnectCalls = notifyCalls = 0;
    loseLink(reported: false);
    _scanResults.clear();
  }

  void loseLink({bool reported = true}) {
    linkUp = false;
    device._connected = false;
    _radio?.dispose();
    _radio = null;
    if (reported) {
      device._connection.add(MeshBleConnectionState.disconnected);
    }
  }

  void failScan(Object error) {
    _scanErrorController.add(error);
    _scanResultsController.addError(error);
    unawaited(stopScan());
  }

  @override
  Future<bool> isSupported() async => supported;

  @override
  Stream<MeshBleAdapterState> get adapterState async* {
    yield adapter;
    yield* _adapterController.stream;
  }

  @override
  Future<MeshBleAdapterState> currentAdapterState() async => adapter;

  @override
  Future<void> turnOn() async {
    adapter = MeshBleAdapterState.on;
    _adapterController.add(adapter);
  }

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
  Object? get lastScanError => startScanError ?? chooserError;

  @override
  Stream<Object> get scanErrors => _scanErrorController.stream;

  @override
  Future<void> startScan({
    required List<String> withServices,
    Duration? timeout,
    bool lowLatency = false,
  }) async {
    startScanCalls++;
    final error = startScanError ?? chooserError;
    if (error != null) {
      throw error is Exception ? error : Exception(error.toString());
    }
    _scanning = true;
    _scanningController.add(true);
    _scanResults.clear();
    if (emitScanDevice) {
      _scanResults.add(
        MeshBleScanResult(
          device: device,
          advertisementData: MeshBleAdvertisementData(
            advName: deviceName,
            serviceUuids: withServices,
          ),
          rssi: 0,
          timeStamp: DateTime.now(),
        ),
      );
    }
    _scanResultsController.add(List.of(_scanResults));
    _onScanResultsController.add(List.of(_scanResults));
    final wait = timeout ?? scanTimeout;
    _scanTimer?.cancel();
    _scanTimer = Timer(wait, () {
      unawaited(stopScan());
    });
  }

  @override
  Future<void> stopScan() async {
    _scanTimer?.cancel();
    _scanTimer = null;
    if (!_scanning) return;
    _scanning = false;
    _scanningController.add(false);
  }

  @override
  Future<List<MeshBleDevice>> systemDevices(List<String> withServices) async =>
      const [];

  @override
  MeshBleDevice deviceFromId(String id, {String platformName = ''}) {
    if (id == device.remoteId.str) return device;
    return FakeBleDevice(this, id, platformName);
  }

  @override
  Future<void> requestPermissions() async {}
}

class FakeBleDevice implements MeshBleDevice {
  FakeBleDevice(this.radio, String id, String name)
    : remoteId = BleRemoteId(id),
      platformName = name,
      advName = name;

  final FakeBleRadio radio;

  @override
  final BleRemoteId remoteId;

  @override
  final String platformName;

  @override
  final String advName;

  bool _connected = false;
  final _connection = StreamController<MeshBleConnectionState>.broadcast();

  late final FakeBleCharacteristic rx = FakeBleCharacteristic(
    radio: radio,
    uuid: MeshCoreUuids.rxCharacteristic,
    serviceUuid: MeshCoreUuids.service,
    properties: const MeshBleCharacteristicProperties(
      write: true,
      writeWithoutResponse: true,
    ),
  );

  late final FakeBleCharacteristic tx = FakeBleCharacteristic(
    radio: radio,
    uuid: MeshCoreUuids.txCharacteristic,
    serviceUuid: MeshCoreUuids.service,
    properties: const MeshBleCharacteristicProperties(notify: true),
  );

  @override
  bool get isConnected => _connected;

  @override
  Stream<MeshBleConnectionState> get connectionState => _connection.stream;

  @override
  Future<void> connect({Duration? timeout}) async {
    radio.connectCalls++;
    if (radio.connectError != null) throw radio.connectError!;
    if (radio.connectHangs) {
      await (radio._pendingConnect = Completer<void>()).future;
    }
    radio.linkUp = true;
    _connected = true;
    final review = radio._radio = ReviewRadio(
      scheduledMessageInterval: const Duration(hours: 1),
      replyDelay: const Duration(hours: 1),
    );
    review.frames.listen(tx._emit);
    _connection.add(MeshBleConnectionState.connected);
    if (radio.dropAfterConnect) {
      radio.dropAfterConnect = false;
      radio.loseLink();
    }
  }

  @override
  Future<void> disconnect() async {
    radio.disconnectCalls++;
    final delay = radio.disconnectDelay;
    if (delay != null) await Future<void>.delayed(delay);
    final pending = radio._pendingConnect;
    radio._pendingConnect = null;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(
        Exception('AbortError: The GATT connect attempt was cancelled.'),
      );
    }
    radio.loseLink();
    final discovery = radio._pendingDiscovery;
    radio._pendingDiscovery = null;
    if (discovery != null && !discovery.isCompleted) {
      discovery.completeError(
        Exception('NetworkError: GATT Server is disconnected.'),
      );
    }
  }

  @override
  Future<int> requestMtu(int mtu) async => mtu;

  @override
  Future<int> readRssi() async => -60;

  @override
  Future<List<MeshBleService>> discoverServices() async {
    if (radio.discoverHangs) {
      radio.discoverHangs = false;
      await (radio._pendingDiscovery = Completer<void>()).future;
    }
    if (!radio.linkUp) {
      throw Exception('NetworkError: GATT Server is disconnected.');
    }
    return [
      MeshBleService(uuid: MeshCoreUuids.service, characteristics: [rx, tx]),
    ];
  }

  @override
  Future<bool?> isPaired() async => true;
}

class FakeBleCharacteristic implements MeshBleCharacteristic {
  FakeBleCharacteristic({
    required this.radio,
    required this.uuid,
    required this.serviceUuid,
    required this.properties,
  });

  final FakeBleRadio radio;

  @override
  final String uuid;

  @override
  final String serviceUuid;

  @override
  final MeshBleCharacteristicProperties properties;

  final _values = StreamController<List<int>>.broadcast();

  void _emit(Uint8List value) => _values.add(value);

  @override
  Stream<List<int>> get onValueReceived => _values.stream;

  @override
  Future<void> write(List<int> value, {bool withoutResponse = false}) async {
    if (!radio.linkUp) {
      throw Exception(
        'NetworkError: GATT Server is disconnected. Cannot perform GATT '
        'operations. (Re)connect first with `device.gatt.connect`.',
      );
    }
    radio._radio?.handle(Uint8List.fromList(value));
  }

  @override
  Future<void> setNotifyValue(bool enable) async {
    radio.notifyCalls++;
    if (!radio.linkUp) {
      throw Exception(
        'NetworkError: GATT Server is disconnected. Cannot perform GATT '
        'operations. (Re)connect first with `device.gatt.connect`.',
      );
    }
    if (radio.notifyError != null) throw radio.notifyError!;
    if (radio.notifyHangs) await Completer<void>().future;
  }
}

MeshBleScanResult fakeScanResult({
  String id = 'AA:BB:CC:DD:EE:01',
  String advName = '',
  String platformName = '',
  int rssi = -60,
}) {
  final radio = FakeBleRadio.native(deviceId: id, deviceName: platformName);
  final device = FakeBleDevice(radio, id, platformName);
  return MeshBleScanResult(
    device: device,
    advertisementData: MeshBleAdvertisementData(advName: advName),
    rssi: rssi,
    timeStamp: DateTime(2026),
  );
}
