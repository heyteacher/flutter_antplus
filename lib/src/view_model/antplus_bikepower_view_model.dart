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
import 'package:flutter_heyteacher_shared_preferences/flutter_heyteacher_shared_preferences.dart';
import 'package:logging/logging.dart';

/// The advanced capabilities of an ANT+ Bike Power Meter.
enum AdvancedCapability {
  ///  8Hz power.
  eightHz('8Hz'),

  /// Power Phase.
  powerPhase('PowerPhase'),

  /// PCO (Pedal Center Offset).
  pco('PCO'),

  /// Rider Position.
  riderPosition('RiderPosition'),

  /// Enable torque barycenter.
  torqueBarycenter('TorqueBarycenter');

  new(this.keyValue);

  /// The key to use for the advanced capability in SharedPreferences.
  final String keyValue;
}

/// A view model managing the connection and telemetry streams for an
/// ANT+ Bike Power Meter.
///
/// Implements [AntplusDeviceViewModel] to handle scanning, connection,
/// and exposes multiple streams containing power, balance, cadence,
/// pedal smoothness, torque effectiveness, and battery information.
class AntplusBikepowerViewModel implements AntplusDeviceViewModel {
  new _() {
    _startListners();
  }

  static final Logger _logger = Logger('AntplusBikepowerViewModel');

  static AntplusBikepowerViewModel? _instance;

  /// The singleton instance of [AntplusBikepowerViewModel].
  // ignore: prefer_constructors_over_static_methods
  static AntplusBikepowerViewModel get instance =>
      _instance ??= AntplusBikepowerViewModel._();

  final BikepowerHostApi _hostApi = BikepowerHostApi();

  final DeviceHostApi _deviceHostApi = DeviceHostApi(
    messageChannelSuffix: AntplusDeviceType.bikepower.name.toUpperCase(),
  );

  StreamSubscription<AntplusAdvancedCapabilitiesData>?
  _onAdvancedCapabilitiesDataStreamSubscription;
  StreamSubscription<AntplusDeviceState>?
  _onDeviceStateChangeStreamSubscription;

  int? _connectedDeviceNumber;
  AntplusPowerChannelPeriod _connectedPowerChannelPeriod =
      AntplusPowerChannelPeriod.period4Hertz;

  ({
    bool? enable8Hertz,
    bool? enablePCO,
    bool? enablePowerPhase,
    bool? enableRiderPosition,
    bool? enableTorqueBarycenter,
  })?
  _pendingSettingsAdvancedCapabilities;

  /// Disposes of the [AntplusBikepowerViewModel] instance.
  void dispose() {
    unawaited(_onAdvancedCapabilitiesDataStreamSubscription?.cancel());
  }

  /// A stream of discovered ANT+ bike power meters.
  @override
  Stream<AntplusDevice> get onScanResultStream => _deviceHostApi.onScanResult();

  /// A stream of the connection state for the bike power device.
  @override
  Stream<AntplusDeviceState> get onDeviceStateChangeStream =>
      _deviceHostApi.onDeviceStateChange().distinct();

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

  /// Returns if [advancedCapability] is enabled in shared preference for the
  /// connected device.
  Future<bool?> initialAdvancedCapabilityEnabled(
    AdvancedCapability advancedCapability,
  ) async => _connectedDeviceNumber == null
      ? null
      : (await SharedPreferencesViewModel.instance.getBool(
              _key(_connectedDeviceNumber, advancedCapability),
            ) ??
            false);

  /// Starts scanning for nearby ANT+ bike power meters.
  @override
  Future<void> startScan() => _hostApi.startScan();

  /// Stops the active scan for bike power meters.
  @override
  Future<void> stopScan() => _hostApi.stopScan();

  /// Connects to a bike power meter with the specified [deviceNumber].
  @override
  Future<void> connect(int deviceNumber) async {
    _logger.finer('<connect>: deviceNumber $deviceNumber');
    // if 8Hertz is enabled, set power channel period to 8Hertz
    // otherwise set power channel period to 4Hertz
    final is8HertzEnabled = await SharedPreferencesViewModel.instance.getBool(
      _key(deviceNumber, AdvancedCapability.eightHz),
    );
    _connectedPowerChannelPeriod = is8HertzEnabled ?? false
        ? AntplusPowerChannelPeriod.period8Hertz
        : AntplusPowerChannelPeriod.period4Hertz;
    _logger.info(
      '(connect) deviceNumber $deviceNumber '
      'power channel period $_connectedPowerChannelPeriodLabel',
    );
    await _hostApi.connect(
      deviceNumber,
      powerChannelPeriod: _connectedPowerChannelPeriod,
    );
    // store deviceNumber for future use
    _connectedDeviceNumber = deviceNumber;
  }

  /// Disconnects from the current bike power meter.
  @override
  Future<void> disconnect() async {
    _logger.info('<disconnect>: deviceNumber $_connectedDeviceNumber');
    await _hostApi.disconnect();
    // clear the connected deviceNumber
    _connectedDeviceNumber = null;
  }

  /// Requests the crank length in millimeters from the bike power meter.
  ///
  /// Listen [onCrankLengthInMmStream] to receive the crank length value.
  Future<void> requestCrankLengthInMm() async {
    _logger.finer(
      '<requestCrankLengthInMm>: deviceNumber $_connectedDeviceNumber ',
    );
    await _hostApi.requestCrankLengthInMm();
  }

  /// Sets the crank length in millimeters for the bike power meter.
  Future<void> setCrankLengthInMm({required double crankLengthInMm}) async {
    _logger.info(
      '<setCrankLengthInMm>: deviceNumber $_connectedDeviceNumber '
      'crankLengthInMm $crankLengthInMm',
    );
    await _hostApi.setCrankLengthInMm(crankLengthInMm: crankLengthInMm);
  }

  /// Requests the advanced capabilities from the bike power meter.
  ///
  /// Listen [onAdvancedCapabilitiesDataStream] to receive the advanced
  /// capabilities value.
  Future<void> requestAdvancedCapabilities() async {
    _logger.finer(
      '<requestAdvancedCapabilities>: deviceNumber $_connectedDeviceNumber ',
    );
    await _hostApi.requestAdvancedCapabilities();
  }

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
  }) async {
    _logger.info(
      '<setAdvancedCapabilities>: deviceNumber $_connectedDeviceNumber '
      'enable8Hertz $enable8Hertz enablePowerPhase $enablePowerPhase enablePCO '
      '$enablePCO enableRiderPosition $enableRiderPosition '
      'enableTorqueBarycenter $enableTorqueBarycenter',
    );
    _pendingSettingsAdvancedCapabilities = (
      enable8Hertz: enable8Hertz,
      enablePowerPhase: enablePowerPhase,
      enablePCO: enablePCO,
      enableRiderPosition: enableRiderPosition,
      enableTorqueBarycenter: enableTorqueBarycenter,
    );
    await _hostApi.setAdvancedCapabilities(
      enable8Hertz: enable8Hertz,
      enablePowerPhase: enablePowerPhase,
      enablePCO: enablePCO,
      enableRiderPosition: enableRiderPosition,
      enableTorqueBarycenter: enableTorqueBarycenter,
    );
  }

  /// Reconnect to the current bike power meter.
  Future<void> _reconnect() async {
    _logger.finer('<_reconnect>: deviceNumber $_connectedDeviceNumber');
    // skip reconnection if there is no connected device
    if (_connectedDeviceNumber == null) return;
    // get the connected device number before resetting it with disconnect
    final deviceNumber = _connectedDeviceNumber!;
    await disconnect();
    // wait 2 seconds for the device to be disconnected
    await Future<void>.delayed(const Duration(seconds: 2));
    // reconnect to the device
    await connect(deviceNumber);
  }

  void _startListners() {
    unawaited(_onAdvancedCapabilitiesDataStreamSubscription?.cancel());
    _onAdvancedCapabilitiesDataStreamSubscription =
        onAdvancedCapabilitiesDataStream.distinct().listen(
          _onAdvancedCapabilitiesDataStream,
        );
    unawaited(_onDeviceStateChangeStreamSubscription?.cancel());
    _onDeviceStateChangeStreamSubscription = onDeviceStateChangeStream.listen(
      _onDeviceStateChangeStream,
    );
  }

  Future<void> _onDeviceStateChangeStream(
    AntplusDeviceState deviceState,
  ) async {
    _logger.finer(
      '<_onDeviceStateChangeStream>: deviceNumber $_connectedDeviceNumber '
      'deviceState ${deviceState.name}',
    );
    // when device state changes in tracking (connected to sensor)
    // enable previous advanced capability stored via setAdvancedCapabilities
    if (deviceState == AntplusDeviceState.tracking) {
      final is8HertzEnabled = await initialAdvancedCapabilityEnabled(
        AdvancedCapability.eightHz,
      );
      final powerPhaseEnabled = await initialAdvancedCapabilityEnabled(
        AdvancedCapability.powerPhase,
      );
      final pcoEnabled = await initialAdvancedCapabilityEnabled(
        AdvancedCapability.pco,
      );
      final riderPositionEnabled = await initialAdvancedCapabilityEnabled(
        AdvancedCapability.riderPosition,
      );
      final torqueBarycenterEnabled = await initialAdvancedCapabilityEnabled(
        AdvancedCapability.torqueBarycenter,
      );
      // if no advanced capability is enabled, don't setAdvancedCapabilities
      if (is8HertzEnabled == null ||
          powerPhaseEnabled == null ||
          pcoEnabled == null ||
          riderPositionEnabled == null ||
          torqueBarycenterEnabled == null) {
        return;
      }
      _logger.info(
        '(_onDeviceStateChangeStream): deviceNumber $_connectedDeviceNumber '
        'shared preferences loaded '
        '(8Hz enabled $is8HertzEnabled '
        'Power Phase enabled $powerPhaseEnabled '
        'PCO enabled $pcoEnabled '
        'Rider Position enabled $riderPositionEnabled '
        'Torque Barycenter enabled '
        '$torqueBarycenterEnabled), set advanced capabilities',
      );
      await setAdvancedCapabilities(
        enable8Hertz: is8HertzEnabled,
        enablePowerPhase: powerPhaseEnabled,
        enablePCO: pcoEnabled,
        enableRiderPosition: riderPositionEnabled,
        enableTorqueBarycenter: torqueBarycenterEnabled,
      );
    } else {
      _pendingSettingsAdvancedCapabilities = null;
    }
  }

  Future<void> _onAdvancedCapabilitiesDataStream(
    AntplusAdvancedCapabilitiesData advancedCapabilities,
  ) async {
    _logger.finer(
      '<_onAdvancedCapabilitiesDataStream>: '
      'deviceNumber $_connectedDeviceNumber '
      '8Hz enabled ${advancedCapabilities.is8HertzEnabled} '
      'Power Phase enabled ${advancedCapabilities.powerPhaseEnabled} '
      'PCO enabled ${advancedCapabilities.pcoEnabled} '
      'Rider Position enabled ${advancedCapabilities.riderPositionEnabled} '
      'Torque Barycenter enabled '
      '${advancedCapabilities.torqueBarycenterEnabled}',
    );
    if (_connectedDeviceNumber == null) {
      _logger.warning(
        '(_onAdvancedCapabilitiesDataStream): '
        'deviceNumber not set, do nothing ',
      );
      _pendingSettingsAdvancedCapabilities = null;
      return;
    }

    if (_pendingSettingsAdvancedCapabilities != null) {
      // found pending setting of advanced capabilities which doesn't match
      // advanced capabilities received from the device,
      // try to set advanced capabilities again
      if ((_pendingSettingsAdvancedCapabilities!.enable8Hertz != null &&
              _pendingSettingsAdvancedCapabilities!.enable8Hertz !=
                  advancedCapabilities.is8HertzEnabled) ||
          (_pendingSettingsAdvancedCapabilities!.enablePowerPhase != null &&
              _pendingSettingsAdvancedCapabilities!.enablePowerPhase !=
                  advancedCapabilities.powerPhaseEnabled) ||
          (_pendingSettingsAdvancedCapabilities!.enablePCO != null &&
              _pendingSettingsAdvancedCapabilities!.enablePCO !=
                  advancedCapabilities.pcoEnabled) ||
          (_pendingSettingsAdvancedCapabilities!.enableRiderPosition != null &&
              _pendingSettingsAdvancedCapabilities!.enableRiderPosition !=
                  advancedCapabilities.riderPositionEnabled) ||
          (_pendingSettingsAdvancedCapabilities!.enableTorqueBarycenter !=
                  null &&
              _pendingSettingsAdvancedCapabilities!.enableTorqueBarycenter !=
                  advancedCapabilities.torqueBarycenterEnabled)) {
        _logger.warning(
          '(_onAdvancedCapabilitiesDataStream): '
          "found pending setting of advanced capabilities which doesn't match "
          'advanced capabilities received from the device, '
          'try to set advanced capabilities again',
        );
        await setAdvancedCapabilities(
          enable8Hertz: _pendingSettingsAdvancedCapabilities!.enable8Hertz,
          enablePowerPhase:
              _pendingSettingsAdvancedCapabilities!.enablePowerPhase,
          enablePCO: _pendingSettingsAdvancedCapabilities!.enablePCO,
          enableRiderPosition:
              _pendingSettingsAdvancedCapabilities!.enableRiderPosition,
          enableTorqueBarycenter:
              _pendingSettingsAdvancedCapabilities!.enableTorqueBarycenter,
        );
        await Future<void>.delayed(const Duration(seconds: 8));
        await setAdvancedCapabilities(
          enable8Hertz: _pendingSettingsAdvancedCapabilities!.enable8Hertz,
          enablePowerPhase:
              _pendingSettingsAdvancedCapabilities!.enablePowerPhase,
          enablePCO: _pendingSettingsAdvancedCapabilities!.enablePCO,
          enableRiderPosition:
              _pendingSettingsAdvancedCapabilities!.enableRiderPosition,
          enableTorqueBarycenter:
              _pendingSettingsAdvancedCapabilities!.enableTorqueBarycenter,
        );
        return;
      }

      // found pending setting of advanced capabilities which matches
      // advanced capabilities received from the device,
      // reset pending setting
      if ((_pendingSettingsAdvancedCapabilities!.enable8Hertz == null ||
              _pendingSettingsAdvancedCapabilities!.enable8Hertz ==
                  advancedCapabilities.is8HertzEnabled) ||
          (_pendingSettingsAdvancedCapabilities!.enablePowerPhase == null ||
              _pendingSettingsAdvancedCapabilities!.enablePowerPhase ==
                  advancedCapabilities.powerPhaseEnabled) ||
          (_pendingSettingsAdvancedCapabilities!.enablePCO == null ||
              _pendingSettingsAdvancedCapabilities!.enablePCO ==
                  advancedCapabilities.pcoEnabled) ||
          (_pendingSettingsAdvancedCapabilities!.enableRiderPosition == null ||
              _pendingSettingsAdvancedCapabilities!.enableRiderPosition ==
                  advancedCapabilities.riderPositionEnabled) ||
          (_pendingSettingsAdvancedCapabilities!.enableTorqueBarycenter ==
                  null ||
              _pendingSettingsAdvancedCapabilities!.enableTorqueBarycenter ==
                  advancedCapabilities.torqueBarycenterEnabled)) {
        _logger.finer(
          '(_onAdvancedCapabilitiesDataStream): '
          'found pending setting of advanced capabilities which matches '
          'advanced capabilities received from the device, '
          'reset pending setting',
        );
        _pendingSettingsAdvancedCapabilities = null;
      }
    }
    _logger.info(
      '(_onAdvancedCapabilitiesDataStream): '
      'deviceNumber $_connectedDeviceNumber,update shared preferenced',
    );
    // when advanced capabilities data is received
    // store to share preference, so it can be retrieved when the device
    // is connected again
    await SharedPreferencesViewModel.instance.setBool(
      _key(_connectedDeviceNumber, AdvancedCapability.eightHz),
      advancedCapabilities.is8HertzEnabled,
    );
    await SharedPreferencesViewModel.instance.setBool(
      _key(_connectedDeviceNumber, AdvancedCapability.powerPhase),
      advancedCapabilities.powerPhaseEnabled,
    );
    await SharedPreferencesViewModel.instance.setBool(
      _key(_connectedDeviceNumber, AdvancedCapability.pco),
      advancedCapabilities.pcoEnabled,
    );
    await SharedPreferencesViewModel.instance.setBool(
      _key(_connectedDeviceNumber, AdvancedCapability.riderPosition),
      advancedCapabilities.riderPositionEnabled,
    );
    await SharedPreferencesViewModel.instance.setBool(
      _key(_connectedDeviceNumber, AdvancedCapability.torqueBarycenter),
      advancedCapabilities.torqueBarycenterEnabled,
    );
    // is 8hz is enabled but power channel period is 4hz
    // or if 8hz is disabled but power channel period is 8hz,
    // reconnect to the device in order to connect with the correct power
    // channel period
    if ((advancedCapabilities.is8HertzEnabled &&
            _connectedPowerChannelPeriod ==
                AntplusPowerChannelPeriod.period4Hertz) ||
        (!advancedCapabilities.is8HertzEnabled &&
            _connectedPowerChannelPeriod ==
                AntplusPowerChannelPeriod.period8Hertz)) {
      _logger.info(
        '(_onAdvancedCapabilitiesDataStream): '
        'deviceNumber $_connectedDeviceNumber '
        '8Hz enabled ${advancedCapabilities.is8HertzEnabled} and '
        'power channel period $_connectedPowerChannelPeriodLabel, '
        'reconnect',
      );
      await _reconnect();
    }
  }

  /// Generates a unique key for the specified [deviceNumber] and
  /// [advancedCapability] for SharedPreferences.
  String _key(int? deviceNumber, AdvancedCapability advancedCapability) =>
      '$deviceNumber.${advancedCapability.keyValue}';

  String get _connectedPowerChannelPeriodLabel =>
      _connectedPowerChannelPeriod == AntplusPowerChannelPeriod.period8Hertz
      ? '8Hz'
      : '4Hz';
}
