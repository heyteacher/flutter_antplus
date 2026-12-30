import 'dart:async';

import 'package:flutter_antplus/flutter_antplus.dart';
import 'package:flutter_heyteacher_locale/flutter_heyteacher_locale.dart'
    show FormatterHelper;
import 'package:flutter_heyteacher_views/flutter_heyteacher_views.dart';
import 'package:material_ui/material_ui.dart';

/// The Ant+ Bike Power Settings widget which shows:
///
/// - Crank length (mm)
/// - Advanced capabilities:
///   - 4Hz
///   - 8Hz
///   - PCO
///   - Power
///   - Rider Position
///   - Torque Barycenter
///
/// Crank length can be updated by the user with a value in range
/// 165 mm - 167 mm with 0.5 mm step.
///
/// Each advanced capability can be enabled or disabled if supported.
///
/// Two callbacks can be provided:
///
/// - [_crankLengthCallback]: callback invokend whenthe crank length is set
///
class AntPlusBikePowerSettingsWidget extends StatefulWidget {
  /// Creates [AntPlusBikePowerSettingsWidget]
  ///
  /// Two callbacks can be provided:
  ///
  /// - [_crankLengthCallback] callback invokend whenthe crank length is set
  const new({super.key, this._crankLengthCallback});

  final Future<void> Function({required double crankLengthInMm})?
  _crankLengthCallback;

  @override
  State<AntPlusBikePowerSettingsWidget> createState() =>
      _AntPlusBikePowerSettingsWidgetState();
}

class _AntPlusBikePowerSettingsWidgetState
    extends State<AntPlusBikePowerSettingsWidget> {
  AntplusAdvancedCapabilitiesData? _advancedCapabilitiesData;

  StreamSubscription<AntplusAdvancedCapabilitiesData>?
  _advCapabilitiesStreamSubscription;

  StreamSubscription<double>? _crankLengthInMmStreamSubscription;

  double? _crankLengthInMm;

  bool? _enable8Hertz;
  bool? _enablePCO;
  bool? _enablePowerPhase;
  bool? _enableRiderPosition;
  bool? _enableTorqueBarycenter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(_init);
  }

  Future<void> _init(_) async {
    unawaited(_advCapabilitiesStreamSubscription?.cancel());
    _advCapabilitiesStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onAdvancedCapabilitiesDataStream
        .distinct()
        .listen((advancedCapabilitiesData) {
          setState(() {
            _advancedCapabilitiesData = advancedCapabilitiesData;
          });
        });
    unawaited(_crankLengthInMmStreamSubscription?.cancel());
    _crankLengthInMmStreamSubscription = AntplusBikepowerViewModel
        .instance
        .onCrankLengthInMmStream
        .distinct()
        .listen((crankLengthInMm) {
          unawaited(
            widget._crankLengthCallback?.call(crankLengthInMm: crankLengthInMm),
          );
          setState(() {
            _crankLengthInMm = crankLengthInMm;
          });
        });
    unawaited(AntplusBikepowerViewModel.instance.requestCrankLengthInMm());
    unawaited(AntplusBikepowerViewModel.instance.requestAdvancedCapabilities());
  }

  @override
  void dispose() {
    super.dispose();
    unawaited(_advCapabilitiesStreamSubscription?.cancel());
    unawaited(_crankLengthInMmStreamSubscription?.cancel());
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            FlutterAntPlusLocalizations.of(context)!.bikePowerSettings,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
      _buildCrankLengthInMmDropDown(
        value: _crankLengthInMm,
        label: FlutterAntPlusLocalizations.of(context)!.crankLengthInMm,
      ),
      _buildCapabilityListTile(
        title: FlutterAntPlusLocalizations.of(context)!.eightHertz,
        value: _advancedCapabilitiesData != null
            ? (
                enabled:
                    _enable8Hertz ?? _advancedCapabilitiesData!.is8HertzEnabled,
                supported: _advancedCapabilitiesData!.is8HertzSupported,
              )
            : null,
        setter: ({required enable}) => setState(() => _enable8Hertz = enable),
      ),
      _buildCapabilityListTile(
        title: FlutterAntPlusLocalizations.of(context)!.pco,
        value: _advancedCapabilitiesData != null
            ? (
                enabled: _enablePCO ?? _advancedCapabilitiesData!.pcoEnabled,
                supported: _advancedCapabilitiesData!.pcoSupported,
              )
            : null,
        setter: ({required enable}) => setState(() => _enablePCO = enable),
      ),
      _buildCapabilityListTile(
        title: FlutterAntPlusLocalizations.of(context)!.powerPhase,
        value: _advancedCapabilitiesData != null
            ? (
                enabled:
                    _enablePowerPhase ??
                    _advancedCapabilitiesData!.powerPhaseEnabled,
                supported: _advancedCapabilitiesData!.powerPhaseSupported,
              )
            : null,
        setter: ({required enable}) =>
            setState(() => _enablePowerPhase = enable),
      ),
      _buildCapabilityListTile(
        title: FlutterAntPlusLocalizations.of(context)!.riderPosition,
        value: _advancedCapabilitiesData != null
            ? (
                enabled:
                    _enableRiderPosition ??
                    _advancedCapabilitiesData!.riderPositionEnabled,
                supported: _advancedCapabilitiesData!.riderPositionSupported,
              )
            : null,
        setter: ({required enable}) =>
            setState(() => _enableRiderPosition = enable),
      ),
      _buildCapabilityListTile(
        title: FlutterAntPlusLocalizations.of(context)!.torqueBarycenter,
        value: _advancedCapabilitiesData != null
            ? (
                enabled:
                    _enableTorqueBarycenter ??
                    _advancedCapabilitiesData!.torqueBarycenterEnabled,
                supported: _advancedCapabilitiesData!.torqueBarycenterSupported,
              )
            : null,
        setter: ({required enable}) =>
            setState(() => _enableTorqueBarycenter = enable),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: IconButton(
          onPressed:
              _enable8Hertz != null ||
                  _enablePCO != null ||
                  _enablePowerPhase != null ||
                  _enableRiderPosition != null ||
                  _enableTorqueBarycenter != null
              ? _applyAdvancedCapabilities
              : null,
          icon: const Icon(Icons.check),
          color: ThemeViewModel.instance.greenColor,
        ),
      ),
    ],
  );

  Future<void> _applyAdvancedCapabilities() async {
    await AntplusBikepowerViewModel.instance.setAdvancedCapabilities(
      enable8Hertz: _enable8Hertz,
      enablePCO: _enablePCO,
      enablePowerPhase: _enablePowerPhase,
      enableRiderPosition: _enableRiderPosition,
      enableTorqueBarycenter: _enableTorqueBarycenter,
    );
    // reset advanced capabilities data and setters after apply, wait for
    // updated data. the advanced capabilities setter sends a request advanced
    // capabilities after update.
    setState(() {
      _advancedCapabilitiesData = null;
      _enable8Hertz = null;
      _enablePCO = null;
      _enablePowerPhase = null;
      _enableRiderPosition = null;
      _enableTorqueBarycenter = null;
    });
  }

  Widget _buildCapabilityListTile({
    required String title,
    required ({bool enabled, bool supported})? value,
    void Function({required bool enable})? setter,
    bool readOnly = false,
  }) => _addDivider(
    child: ListTile(
      title: Text(title),
      subtitle: value != null
          ? Text(
              value.supported
                  ? FlutterAntPlusLocalizations.of(context)!.supported
                  : FlutterAntPlusLocalizations.of(context)!.notSupported,
              style: TextStyle(
                color:
                    (value.supported
                            ? ThemeViewModel.instance.greenColor
                            : ThemeViewModel.instance.colorScheme.onError)
                        .withValues(alpha: 0.5),
              ),
            )
          : null,
      trailing: value == null
          ? _buildProgressIndicator()
          : Switch(
              value: value.enabled,
              onChanged: readOnly || !value.supported
                  ? null
                  : (value) => setter?.call(enable: value),
            ),
    ),
  );

  Widget _buildCrankLengthInMmDropDown({
    required double? value,
    required String label,
  }) => _addDivider(
    child: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: ListTile(
        trailing: value == null ? _buildProgressIndicator() : null,
        title: value != null
            ? GenericsDropDownMenu<double?>(
                isDense: true,
                label: label,
                // Generate values from 165mm to 175mm with 0.5mm increments.
                values: List.generate(20, (index) => 165 + (index * 0.5))
                    .map(
                      (e) => (
                        value: e,
                        label: FormatterHelper.doubleFormat(e),
                        icon: Icon(
                          Icons.change_circle,
                          color: ThemeViewModel.instance.blueColor,
                        ),
                      ),
                    )
                    .toList(),
                onSelected: (selectedValue, {index}) {
                  if (selectedValue != null) {
                    setState(() => _crankLengthInMm = null);
                    unawaited(
                      AntplusBikepowerViewModel.instance.setCrankLengthInMm(
                        crankLengthInMm: selectedValue,
                      ),
                    );
                  }
                },
                initialSelection: value,
              )
            : null,
      ),
    ),
  );

  ProgressIndicatorWidget _buildProgressIndicator() => ProgressIndicatorWidget(
    timeoutWidget: Icon(
      Icons.error,
      color: ThemeViewModel.instance.colorScheme.onError,
    ),
  );

  Column _addDivider({
    required Widget child,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
  }) => Column(
    crossAxisAlignment: crossAxisAlignment,
    children: [
      Center(child: child),
      const Divider(height: 1, color: Colors.white24),
    ],
  );
}
