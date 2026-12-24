import 'dart:async';

import 'package:flutter_antplus/flutter_antplus.dart';
import 'package:flutter_antplus/src/pigeons/bikepower.g.dart'
    show
        AntplusForceAngleData,
        AntplusPCOData,
        AntplusPedalSmoothnessData,
        AntplusRiderPosition,
        AntplusTorqueEffectivenessData,
        BikepowerHostApi;
import 'package:flutter_antplus/src/pigeons/device.g.dart';

/// A view model managing the connection and telemetry streams for an
/// ANT+ Bike Power Meter.
///
/// Implements [AntplusDeviceViewModel] to handle scanning, connection,
/// and exposes multiple streams containing power, balance, cadence,
/// pedal smoothness, torque effectiveness, and battery information.
class AntplusBikepowerViewModel implements AntplusDeviceViewModel {
  new _();

  static AntplusBikepowerViewModel? _instance;

  /// The singleton instance of [AntplusBikepowerViewModel].
  // ignore: prefer_constructors_over_static_methods
  static AntplusBikepowerViewModel get instance =>
      _instance ??= AntplusBikepowerViewModel._();

  final BikepowerHostApi _hostApi = BikepowerHostApi();
  final DeviceHostApi _deviceHostApi = DeviceHostApi(
    messageChannelSuffix: AntplusDeviceType.bikepower.name.toUpperCase(),
  );

  /// A stream of discovered ANT+ bike power meters.
  @override
  Stream<AntplusDevice> get onScanResultStream => _deviceHostApi.onScanResult();

  /// A stream of the connection state for the bike power device.
  @override
  Stream<AntplusDeviceState> get onDeviceStateChangeStream =>
      _deviceHostApi.onDeviceStateChange();

  /// A stream of the battery status of the bike power sensor.
  @override
  Stream<AntplusBatteryStatus> get onBatteryStatusDataStream =>
      _deviceHostApi.onBatteryStatusData();

  /// A stream of the real-time power value in watts (W).
  Stream<int> get onPowerDataStream => _hostApi.onPowerData();

  /// A stream of the pedal power balance percentage.
  Stream<int> get onBalanceDataStream => _hostApi.onBalanceData();

  /// A stream of pedal smoothness data containing left and right
  /// smoothness percentages.
  Stream<AntplusPedalSmoothnessData> get onPedalSmoothnessDataStream =>
      _hostApi.onPedalSmoothnessData();

  /// A stream of torque effectiveness data containing left and right
  /// torque effectiveness percentages.
  Stream<AntplusTorqueEffectivenessData> get onTorqueEffectivenessDataStream =>
      _hostApi.onTorqueEffectivenessData();

  /// A stream of the real-time cadence value in revolutions per minute (rpm)
  /// calculated by the power meter.
  Stream<int> get onCadenceDataStream => _hostApi.onCadenceData();

  /// A stream of crank length data from the bike power meter in millimeters.
  Stream<double> get onCrankLengthInMmStream => _hostApi.onCrankLengthInMm();

  /// A stream of advanced capabilities data from the bike power meter.
  Stream<AntplusAdvancedCapabilitiesData>
  get onAdvancedCapabilitiesDataStream => _hostApi.onAdvancedCapabilitiesData();

  /// A stream of right force angle data from the bike power meter.
  Stream<AntplusForceAngleData> get onRightForceAngleDataStream =>
      _hostApi.onRightForceAngleData();

  /// A stream of left force angle data from the bike power meter.
  Stream<AntplusForceAngleData> get onLeftForceAngleDataStream =>
      _hostApi.onLeftForceAngleData();

  /// A stream of PCO data from the bike power meter.
  Stream<AntplusPCOData> get onPCODataStream => _hostApi.onPCOData();

  /// A stream of rider position data from the bike power meter.
  Stream<AntplusRiderPosition> get onRiderPositionDataStream =>
      _hostApi.onRiderPositionData();

  /// A stream of torque barycenter angle data from the bike power meter.
  Stream<int> get onTorqueBarycenterAngleDataStream =>
      _hostApi.onTorqueBarycenterAngleData();

  /// Starts scanning for nearby ANT+ bike power meters.
  @override
  Future<void> startScan() => _hostApi.startScan();

  /// Stops the active scan for bike power meters.
  @override
  Future<void> stopScan() => _hostApi.stopScan();

  /// Connects to a bike power meter with the specified [deviceNumber] and
  /// [powerChannelPeriod] (default is
  /// [AntplusPowerChannelPeriod.period4Hertz]).
  @override
  Future<void> connect(
    int deviceNumber, {
    AntplusPowerChannelPeriod? powerChannelPeriod,
  }) => _hostApi.connect(
    deviceNumber,
    powerChannelPeriod:
        powerChannelPeriod ?? AntplusPowerChannelPeriod.period4Hertz,
  );

  /// Disconnects from the current bike power meter.
  @override
  Future<void> disconnect() => _hostApi.disconnect();

  /// Sets the crank length in millimeters for the bike power meter.
  Future<void> setCrankLengthInMm({required double crankLengthInMm}) =>
      _hostApi.setCrankLengthInMm(crankLengthInMm: crankLengthInMm);

  /// Requests the crank length in millimeters from the bike power meter.
  ///
  /// Listen [onCrankLengthInMmStream] to receive the crank length value.
  Future<void> requestCrankLengthInMm() => _hostApi.requestCrankLengthInMm();

  /// Requests the advanced capabilities from the bike power meter.
  ///
  /// Listen [onAdvancedCapabilitiesDataStream] to receive the advanced
  /// capabilities value.
  Future<void> requestAdvancedCapabilities() =>
      _hostApi.requestAdvancedCapabilities();

  /// Enable or disable the bike power advanced capabilities.
  ///
  /// If [enable8Hertz] is true, the bike power will send data at 8Hz frequency,
  /// if false, the bike power will send data at 4Hz frequency, if null ignore
  /// setting.
  /// If [enablePowerPhase] is true, Power Phase is enabled,
  /// if false, Power Phase is disabled, if null ignore setting.
  /// If [enablePCO] is true, PCO is enabled,
  /// if false, PCO is disabled, if null ignore setting.
  /// If [enableRiderPosition] is true, Rider Position is enabled,
  /// if false, Rider Position is disabled, if null ignore setting.
  /// If [enableTorqueBarycenter] is true, Torque Barycenter is enabled,
  /// if false, Torque Barycenter is disabled, if null ignore setting.
  Future<void> setAdvancedCapabilities({
    bool? enable8Hertz,
    bool? enablePowerPhase,
    bool? enablePCO,
    bool? enableRiderPosition,
    bool? enableTorqueBarycenter,
  }) => _hostApi.setAdvancedCapabilities(
    enable8Hertz: enable8Hertz,
    enablePowerPhase: enablePowerPhase,
    enablePCO: enablePCO,
    enableRiderPosition: enableRiderPosition,
    enableTorqueBarycenter: enableTorqueBarycenter,
  );
}
