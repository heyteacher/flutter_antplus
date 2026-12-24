import 'dart:async';

import 'package:flutter_antplus/flutter_antplus.dart';
import 'package:flutter_antplus/src/pigeons/device.g.dart';
import 'package:flutter_antplus/src/pigeons/heartrate.g.dart';

/// A view model managing the connection and data stream for an
/// ANT+ Heart Rate Monitor (HRM).
///
/// Implements [AntplusDeviceViewModel] to handle scanning, connection,
/// and provides the [onHeartRateDataStream] to read heart rate values.
class AntplusHeartrateViewModel implements AntplusDeviceViewModel {
  new _();

  static AntplusHeartrateViewModel? _instance;

  /// The singleton instance of [AntplusHeartrateViewModel].
  // ignore: prefer_constructors_over_static_methods
  static AntplusHeartrateViewModel get instance =>
      _instance ??= AntplusHeartrateViewModel._();

  final HeartrateHostApi _hostApi = HeartrateHostApi();
  final DeviceHostApi _deviceHostApi = DeviceHostApi(
    messageChannelSuffix: AntplusDeviceType.heartrate.name.toUpperCase(),
  );

  /// A stream of discovered ANT+ heart rate devices.
  @override
  Stream<AntplusDevice> get onScanResultStream => _deviceHostApi.onScanResult();

  /// A stream of the connection state for the heart rate device.
  @override
  Stream<AntplusDeviceState> get onDeviceStateChangeStream =>
      _deviceHostApi.onDeviceStateChange();

  /// A stream of the battery status of the bike power sensor.
  @override
  Stream<AntplusBatteryStatus> get onBatteryStatusDataStream =>
      _deviceHostApi.onBatteryStatusData();

  /// A stream of the real-time heart rate value in beats per minute (bpm).
  Stream<int> get onHeartRateDataStream => _hostApi.onHeartRateData();

  /// Starts scanning for nearby ANT+ heart rate monitors.
  @override
  Future<void> startScan() => _hostApi.startScan();

  /// Stops the active scan for heart rate monitors.
  @override
  Future<void> stopScan() => _hostApi.stopScan();

  /// Connects to a heart rate monitor with the specified [deviceNumber].
  @override
  Future<void> connect(int deviceNumber) => _hostApi.connect(deviceNumber);

  /// Disconnects from the current heart rate monitor.
  @override
  Future<void> disconnect() => _hostApi.disconnect();
}
