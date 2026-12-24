import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    // dart
    dartOptions: DartOptions(),
    dartOut: 'lib/src/pigeons/bikepower.g.dart',
    dartPackageName: 'bikepower',
    // kotkin
    kotlinOptions: KotlinOptions(
      package: 'me.heyteacher.flutter_antplus.bikepower.pigeons',
    ),
    kotlinOut: 'android/src/main/kotlin/me/heyteacher/flutter_antplus/bikepower/pigeons/BikepowerPigeon.g.kt',
  ),
)
@HostApi()
abstract class BikepowerHostApi {
  // scanning
  void startScan();
  void stopScan();
  // connection
  void connect(
    int deviceNumber, {
    AntplusPowerChannelPeriod powerChannelPeriod =
        AntplusPowerChannelPeriod.period4Hertz,
  });
  void disconnect();
  // crank length
  void requestCrankLengthInMm();
  void setCrankLengthInMm({required double crankLengthInMm});
  // advanced capabilities
  void requestAdvancedCapabilities();
  void setAdvancedCapabilities({
    bool? enable8Hertz,
    bool? enablePowerPhase,
    bool? enablePCO,
    bool? enableRiderPosition,
    bool? enableTorqueBarycenter,
  });
  Stream<int> onPowerData();
  Stream<int> onCadenceData();
  Stream<int> onBalanceData();
  Stream<AntplusPedalSmoothnessData> onPedalSmoothnessData();
  Stream<AntplusTorqueEffectivenessData> onTorqueEffectivenessData();
  Stream<double> onCrankLengthInMm();
  Stream<AntplusAdvancedCapabilitiesData> onAdvancedCapabilitiesData();
  Stream<AntplusForceAngleData> onRightForceAngleData();
  Stream<AntplusForceAngleData> onLeftForceAngleData();
  Stream<AntplusPCOData> onPCOData();
  Stream<AntplusRiderPosition> onRiderPositionData();
  Stream<int> onTorqueBarycenterAngleData();
}

enum AntplusPowerChannelPeriod { period4Hertz, period8Hertz }

class AntplusPedalSmoothnessData {
  const new({
    required this.isCombinedPedalSmoothness,
    required this.leftPedalSmoothness,
    required this.rightPedalSmoothness,
    required this.combinedPedalSmoothness,
  });

  final bool isCombinedPedalSmoothness;
  final int? leftPedalSmoothness;
  final int? rightPedalSmoothness;
  final int? combinedPedalSmoothness;
}

class AntplusTorqueEffectivenessData {
  const new({
    required this.leftTorqueEffectiveness,
    required this.rightTorqueEffectiveness,
  });

  final int leftTorqueEffectiveness;
  final int rightTorqueEffectiveness;
}

class AntplusAdvancedCapabilitiesData {
  const new({
    required this.is4HertzSupported,
    required this.is4HertzEnabled,
    required this.is8HertzSupported,
    required this.is8HertzEnabled,
    required this.powerPhaseSupported,
    required this.powerPhaseEnabled,
    required this.pcoSupported,
    required this.pcoEnabled,
    required this.riderPositionSupported,
    required this.riderPositionEnabled,
    required this.torqueBarycenterSupported,
    required this.torqueBarycenterEnabled,
  });

  final bool is4HertzSupported;
  final bool is4HertzEnabled;
  final bool is8HertzSupported;
  final bool is8HertzEnabled;
  final bool powerPhaseSupported;
  final bool powerPhaseEnabled;
  final bool pcoSupported;
  final bool pcoEnabled;
  final bool riderPositionSupported;
  final bool riderPositionEnabled;
  final bool torqueBarycenterSupported;
  final bool torqueBarycenterEnabled;
}

class AntplusPCOData {
  const new({
    required this.rightPCO,
    required this.leftPCO,
    required this.cadence,
  });
  final int rightPCO;
  final int leftPCO;
  final int cadence;
}

enum AntplusRiderPosition {
  seated,
  transitionToSeated,
  standing,
  transitionToStranding,
}

class AntplusForceAngleData {
  new({
    required this.startAngle,
    required this.endAngle,
    required this.startPeakAngle,
    required this.endPeakAngle,
    required this.averageTorque,
  });

  final int startAngle;
  final int endAngle;
  final int startPeakAngle;
  final int endPeakAngle;
  final int averageTorque;
}
