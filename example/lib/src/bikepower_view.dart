import 'dart:async';

import 'package:flutter_antplus/flutter_antplus.dart';
import 'package:flutter_antplus_demo/src/device_view_state.dart';
import 'package:material_ui/material_ui.dart';

/// A widget that displays real-time telemetry from an ANT+ Bike Power Meter.
///
/// Displays metrics such as power output (W), cadence (rpm), pedal balance (%),
/// pedal smoothness (%), torque effectiveness (%), and battery status.
@visibleForTesting
class BikepowerView extends StatefulWidget {
  /// Creates a [BikepowerView].
  const new({super.key});

  @override
  State<BikepowerView> createState() => _BikepowerViewState();
}

class _BikepowerViewState extends DeviceViewState<BikepowerView> {
  int? _watt;
  int? _cadence;
  int? _balance;
  AntplusPedalSmoothnessData? _pedalSmoothnessData;
  AntplusTorqueEffectivenessData? _torqueEffectivenessData;
  AntplusRiderPosition? _riderPosition;
  AntplusForceAngleData? _rightForceAngleData;
  AntplusForceAngleData? _leftForceAngleData;
  AntplusPCOData? _pcoData;
  int? _torqueBarycenterAngleData;
  AntplusAdvancedCapabilitiesData? _advancedCapabilitiesData;

  StreamSubscription<int>? _onPowerDataStreamSubscription;
  StreamSubscription<int>? _onCadenceDataStreamSubscription;
  StreamSubscription<int>? _onBalanceDataStreamSubscription;
  StreamSubscription<AntplusPedalSmoothnessData>?
  _onPedalSmoothnessDataStreamSubscription;
  StreamSubscription<AntplusTorqueEffectivenessData>?
  _onTorqueEffectivenessDataStreamSubscription;
  StreamSubscription<AntplusRiderPosition>?
  _onRiderPositionDataStreamSubscription;
  StreamSubscription<AntplusForceAngleData>?
  _onRightForceAngleDataStreamSubscription;
  StreamSubscription<AntplusForceAngleData>?
  _onLeftForceAngleDataStreamSubscription;
  StreamSubscription<AntplusPCOData>? _onPCODataStreamSubscription;
  StreamSubscription<int>? _onTorqueBarycenterAngleDataStreamSubscription;
  StreamSubscription<AntplusAdvancedCapabilitiesData>?
  _onAdvancedCapabilitiesDataStreamSubscription;

  bool? _initialPCOEnabled;
  bool? _initialPowerPhaseEnabled;
  bool? _initialRiderPositionEnabled;
  bool? _initialTorqueBarycenterEnabled;

  @override
  AntplusDeviceViewModel get deviceViewModel =>
      AntplusBikepowerViewModel.instance;

  @override
  void dispose() {
    unawaited(_onPowerDataStreamSubscription?.cancel());
    unawaited(_onCadenceDataStreamSubscription?.cancel());
    unawaited(_onBalanceDataStreamSubscription?.cancel());
    unawaited(_onPedalSmoothnessDataStreamSubscription?.cancel());
    unawaited(_onTorqueEffectivenessDataStreamSubscription?.cancel());
    unawaited(_onRightForceAngleDataStreamSubscription?.cancel());
    unawaited(_onLeftForceAngleDataStreamSubscription?.cancel());
    unawaited(_onPCODataStreamSubscription?.cancel());
    unawaited(_onRiderPositionDataStreamSubscription?.cancel());
    unawaited(_onTorqueBarycenterAngleDataStreamSubscription?.cancel());
    unawaited(_onAdvancedCapabilitiesDataStreamSubscription?.cancel());
    super.dispose();
  }

  @override
  Future<void> init(_) async {
    await super.init(null);
    _onPowerDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onPowerDataStream
        .listen((watt) => setState(() => _watt = watt));
    _onBalanceDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onBalanceDataStream
        .listen((balance) => setState(() => _balance = balance));
    _onCadenceDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onCadenceDataStream
        .listen((event) => setState(() => _cadence = event));
    _onPedalSmoothnessDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onPedalSmoothnessDataStream
        .listen((event) => setState(() => _pedalSmoothnessData = event));
    _onTorqueEffectivenessDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onTorqueEffectivenessDataStream
        .listen((event) => setState(() => _torqueEffectivenessData = event));
    _onRightForceAngleDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onRightForceAngleDataStream
        .listen((event) => setState(() => _rightForceAngleData = event));
    _onLeftForceAngleDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onLeftForceAngleDataStream
        .listen((event) => setState(() => _leftForceAngleData = event));
    _onPCODataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onPCODataStream
        .listen((event) => setState(() => _pcoData = event));
    _onRiderPositionDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onRiderPositionDataStream
        .listen((event) => setState(() => _riderPosition = event));
    _onTorqueBarycenterAngleDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onTorqueBarycenterAngleDataStream
        .listen((event) => setState(() => _torqueBarycenterAngleData = event));
    _onAdvancedCapabilitiesDataStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onAdvancedCapabilitiesDataStream
        .listen((event) => setState(() => _advancedCapabilitiesData = event));
  }

  @override
  Future<void> onDeviceStateChange(AntplusDeviceState deviceState) async {
    if (deviceState == AntplusDeviceState.tracking) {
      _initialPCOEnabled = await AntplusBikepowerViewModel.instance
          .initialAdvancedCapabilityEnabled(AdvancedCapability.pco);
      _initialPowerPhaseEnabled = await AntplusBikepowerViewModel.instance
          .initialAdvancedCapabilityEnabled(AdvancedCapability.powerPhase);
      _initialRiderPositionEnabled = await AntplusBikepowerViewModel.instance
          .initialAdvancedCapabilityEnabled(AdvancedCapability.riderPosition);
      _initialTorqueBarycenterEnabled = await AntplusBikepowerViewModel.instance
          .initialAdvancedCapabilityEnabled(
            AdvancedCapability.torqueBarycenter,
          );
    }
    super.onDeviceStateChange(deviceState);
  }

  @override
  Future<void> disconnect() async {
    _watt = null;
    _balance = null;
    _cadence = null;
    _pedalSmoothnessData = null;
    _torqueEffectivenessData = null;
    _rightForceAngleData = null;
    _leftForceAngleData = null;
    _pcoData = null;
    _riderPosition = null;
    _torqueBarycenterAngleData = null;
    await super.disconnect();
  }

  @override
  List<Widget>? get extraButtons => [const AntPlusBikePowerSettingsButton()];

  @override
  List<TableRow> get tableRows => [
    tableRow('Power', _watt, unit: 'w'),
    tableRow('Balance', _balance, unit: '%'),
    tableRow('Cadence', _cadence, unit: 'rpm'),
    // pedal smoothness
    if (_pedalSmoothnessData?.isCombinedPedalSmoothness ?? false)
      tableRow(
        'Combined Pedal Smoothness',
        _pedalSmoothnessData?.combinedPedalSmoothness,
        unit: '%',
      )
    else
      tableRow(
        'Pedal Smoothness',
        'L ${_pedalSmoothnessData?.leftPedalSmoothness ?? '-'}% '
            'R ${_pedalSmoothnessData?.rightPedalSmoothness ?? '-'}%',
      ),
    tableRow(
      'Torque Effectiveness',
      'L ${_torqueEffectivenessData?.leftTorqueEffectiveness ?? '-'}% '
          'R ${_torqueEffectivenessData?.rightTorqueEffectiveness ?? '-'}%',
    ),
    tableRow('Battery Status', batteryStatus?.name),
    tableRow(
      'Right Force Angle',
      'Start ${_rightForceAngleData?.startAngle ?? '-'}° '
          'End ${_rightForceAngleData?.endAngle ?? '-'}°\n'
          'Peak Start ${_rightForceAngleData?.startPeakAngle ?? '-'}° '
          'End ${_rightForceAngleData?.endPeakAngle ?? '-'}°',
      enabled:
          _advancedCapabilitiesData?.powerPhaseEnabled ??
          _initialPowerPhaseEnabled,
    ),
    tableRow(
      'Left Force Angle',
      'Start ${_leftForceAngleData?.startAngle ?? '-'}° '
          'End ${_leftForceAngleData?.endAngle ?? '-'}°\n'
          'Peak Start ${_leftForceAngleData?.startPeakAngle ?? '-'}° '
          'End ${_leftForceAngleData?.endPeakAngle ?? '-'}°',
      enabled:
          _advancedCapabilitiesData?.powerPhaseEnabled ??
          _initialPowerPhaseEnabled,
    ),
    tableRow(
      'PCO',
      'L ${_pcoData?.leftPCO ?? '-'} mm '
          'R ${_pcoData?.rightPCO ?? '-'} mm',
      enabled: _advancedCapabilitiesData?.pcoEnabled ?? _initialPCOEnabled,
    ),
    tableRow(
      'Rider Position',
      _riderPosition?.name,
      enabled:
          _advancedCapabilitiesData?.riderPositionEnabled ??
          _initialRiderPositionEnabled,
    ),
    tableRow(
      'Torque Barycenter Angle',
      _torqueBarycenterAngleData,
      unit: '°',
      enabled:
          _advancedCapabilitiesData?.torqueBarycenterEnabled ??
          _initialTorqueBarycenterEnabled,
    ),
  ];
}
