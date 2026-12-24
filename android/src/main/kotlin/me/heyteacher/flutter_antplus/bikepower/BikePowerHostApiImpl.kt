package me.heyteacher.flutter_antplus.bikepower

import android.content.Context
import be.glever.ant.channel.AntChannel
import be.glever.antplus.common.datapage.AbstractAntPlusDataPage
import be.glever.antplus.common.datapage.DataPage46Request
import be.glever.antplus.common.datapage.DataPage51ProductInformation
import be.glever.antplus.common.datapage.DataPage52BatteryStatus
import be.glever.antplus.common.datapage.registry.AbstractDataPageRegistry
import be.glever.antplus.power.PowerChannel
import be.glever.antplus.power.datapage.PowerDataPageRegistry
import be.glever.antplus.power.datapage.cycling_dynamics.PowerDataPage14TorqueBarycenter
import be.glever.antplus.power.datapage.cycling_dynamics.PowerDataPageE0RightForceAngle
import be.glever.antplus.power.datapage.cycling_dynamics.PowerDataPageE1LeftForceAngle
import be.glever.antplus.power.datapage.cycling_dynamics.PowerDataPageE2PedalPosition
import be.glever.antplus.power.datapage.main.PowerDataPage02GetSetParameters
import be.glever.antplus.power.datapage.main.PowerDataPage10PowerOnly
import be.glever.antplus.power.datapage.main.PowerDataPage13TorqueEffectivenessPedalSmoothness
import be.glever.antplus.power.datapage.main.PowerDataSubPage01CrankParameters
import be.glever.antplus.power.datapage.main.PowerDataSubPageFEAdvancedCapabilities2
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.launch
import me.heyteacher.flutter_antplus.AbstractHostApi
import me.heyteacher.flutter_antplus.bikepower.pigeons.AntplusAdvancedCapabilitiesData
import me.heyteacher.flutter_antplus.bikepower.pigeons.AntplusForceAngleData
import me.heyteacher.flutter_antplus.bikepower.pigeons.AntplusPCOData
import me.heyteacher.flutter_antplus.bikepower.pigeons.AntplusPedalSmoothnessData
import me.heyteacher.flutter_antplus.bikepower.pigeons.AntplusRiderPosition
import me.heyteacher.flutter_antplus.bikepower.pigeons.AntplusTorqueEffectivenessData
import me.heyteacher.flutter_antplus.bikepower.pigeons.BikepowerHostApi
import me.heyteacher.flutter_antplus.bikepower.pigeons.AntplusPowerChannelPeriod
import me.heyteacher.flutter_antplus.device.pigeons.AntplusBatteryStatus
import me.heyteacher.flutter_antplus.device.pigeons.AntplusDevice
import me.heyteacher.flutter_antplus.device.pigeons.AntplusDeviceType
import me.heyteacher.flutter_antplus.logging.LoggingHostApiImpl
import me.heyteacher.flutter_antplus.logging.pigeons.AntplusLogLevel
import me.heyteacher.flutter_antplus.usb_adapter.UsbAdapterHostApiImpl
import me.heyteacher.flutter_antplus.usb_adapter.UsbAntplusAdapterManager

/**
 * Android implementation of the [me.heyteacher.flutter_antplus.bikepower.pigeons.BikepowerHostApi]
 * Pigeon interface with j-antplus Java library
 *
 * Manages scanning, connection, and bike power subscriptions for an ANT+ Bike Power Meter.

 * Listen and forward to Flutter of:
 * - scan results
 * - device state
 * - battery status
 * - power in watt
 * - cadence in rpm
 * - balance in percentage
 * - pedal smoothness
 * - torque effectiveness
 *
 * In 8 Hz transmission (if supported and enabled) listen and forward to Flutter of:
 * - left and right force angle (if supported and enabled)
 * - PCO (if supported and enabled)
 * - rider position (if supported and enabled)
 * - torque barycenter (if supported and enabled)
 *
 * Requests, forwarding to Flutter, and sets of:
 * - crank length in mm
 * - advanced capabilities
 *   - 4Hz
 *   - 8Hz
 *   - PCO
 *   - Power Phase
 *   - Rider Position
 *   - Torque Barycenter
 *
 * @param binaryMessenger the Flutter binary messenger for Pigeon channel registration
 */
class BikePowerHostApiImpl(
    binaryMessenger: BinaryMessenger,
    context: Context,
    loggingHostApi: LoggingHostApiImpl,
    usbAdapterHostApi: UsbAdapterHostApiImpl
) : AbstractHostApi(
    binaryMessenger, context, loggingHostApi, usbAdapterHostApi
), BikepowerHostApi {
    companion object {
        private val _TAG: String = BikePowerHostApiImpl::class.java.simpleName
    }
    //private var _deviceNumber: Long? = null
    private var _advancedCapabilities: PowerDataSubPageFEAdvancedCapabilities2? = null
    private val _powerDataPageRegistry = PowerDataPageRegistry()
    private val _powerFlow = MutableSharedFlow<Long>(replay = 0)
    private val _cadenceFlow = MutableSharedFlow<Long>(replay = 0)
    private val _balanceFlow = MutableSharedFlow<Long>(replay = 0)
    private val _pedalSmoothnessFlow = MutableSharedFlow<AntplusPedalSmoothnessData>(replay = 0)
    private val _torqueEffectivenessFlow =
        MutableSharedFlow<AntplusTorqueEffectivenessData>(replay = 0)
    private val _crankLengthInMmFlow = MutableSharedFlow<Double>(replay = 0)
    private val _advancedCapabilitiesFlow =
        MutableSharedFlow<AntplusAdvancedCapabilitiesData>(replay = 0)
    private val _rightForceAngleFlow = MutableSharedFlow<AntplusForceAngleData>(replay = 0)
    private val _leftForceAngleFlow = MutableSharedFlow<AntplusForceAngleData>(replay = 0)
    private val _pcoFlow = MutableSharedFlow<AntplusPCOData>(replay = 0)
    private val _riderPositionFlow = MutableSharedFlow<AntplusRiderPosition>(replay = 0)
    private val _torqueBarycenterAngleFlow = MutableSharedFlow<Long>(replay = 0)
    private var _powerChannelPeriod = AntplusPowerChannelPeriod.PERIOD4HERTZ

    /**
     * Registers all Pigeon Host APIs and event stream handlers on initialization.
     */
    init {
        BikepowerHostApi.setUp(binaryMessenger, this)
    }

    override fun onPowerData(): Flow<Long> {
        return _powerFlow
    }

    override fun onCadenceData(): Flow<Long> {
        return _cadenceFlow
    }

    override fun onBalanceData(): Flow<Long> {
        return _balanceFlow
    }

    override fun onPedalSmoothnessData(): Flow<AntplusPedalSmoothnessData> {
        return _pedalSmoothnessFlow
    }

    override fun onTorqueEffectivenessData(): Flow<AntplusTorqueEffectivenessData> {
        return _torqueEffectivenessFlow
    }

    override fun onCrankLengthInMm(): Flow<Double> {
        return _crankLengthInMmFlow
    }

    override fun onAdvancedCapabilitiesData(): Flow<AntplusAdvancedCapabilitiesData> {
        return _advancedCapabilitiesFlow
    }

    override fun onRightForceAngleData(): Flow<AntplusForceAngleData> {
        return _rightForceAngleFlow
    }

    override fun onLeftForceAngleData(): Flow<AntplusForceAngleData> {
        return _leftForceAngleFlow
    }

    override fun onPCOData(): Flow<AntplusPCOData> {
        return _pcoFlow
    }

    override fun onRiderPositionData(): Flow<AntplusRiderPosition> {
        return _riderPositionFlow
    }

    override fun onTorqueBarycenterAngleData(): Flow<Long> {
        return _torqueBarycenterAngleFlow
    }

    override fun deviceType(): AntplusDeviceType {
        return AntplusDeviceType.BIKEPOWER
    }

    override fun dataRegistry(): AbstractDataPageRegistry {
        return _powerDataPageRegistry
    }

    override fun deviceChannel(deviceNumber: Long?): AntChannel {
        log(
            tag = _TAG,
            level = AntplusLogLevel.INFO,
            message = "<deviceChannel>: deviceNumber $deviceNumber powerChannelPeriod $_powerChannelPeriod"
        )
        return PowerChannel(
            UsbAntplusAdapterManager.getInstance().getAntplusUsbAdapter(), deviceNumber,
            be.glever.antplus.power.constants.PowerChannelPeriod.valueOf(_powerChannelPeriod.name)
        )

    }

    /**
     * Connects to the bike power meter identified by the device number with specified period
     * (4 Hertz or 8 Hertz).
     * @param deviceNumber the device number
     */
    override fun connect(deviceNumber: Long) {
        super.connect(deviceNumber)
        requestAdvancedCapabilities()
    }

    /**
     * Connects to the bike power meter identified by the device number with specified period
     * (4 Hertz or 8 Hertz).
     * @param deviceNumber the device number
     * @param powerChannelPeriod the period (4 Hertz or 8 Hertz).
     */
    override fun connect(deviceNumber: Long, powerChannelPeriod: AntplusPowerChannelPeriod) {
        _powerChannelPeriod = powerChannelPeriod
        this.connect(deviceNumber)
    }

    override fun handleScanDataPage(dataPage: AbstractAntPlusDataPage) {
        if (dataPage is DataPage51ProductInformation) {
                scope.launch {
                    scanResultFlow.emit(
                        AntplusDevice(
                            dataPage.deviceNumber,
                            dataPage.deviceNumberAsString,
                            deviceType()
                        )
                    )
            }
        }
    }

    override fun handleConnectedDataPage(dataPage: AbstractAntPlusDataPage) {
        when (dataPage) {
            is PowerDataPage10PowerOnly -> {
                scope.launch {
                    _powerFlow.emit(dataPage.instantaneousPower.toLong())
                    _cadenceFlow.emit(dataPage.instantaneousCadence.toLong())
                    _balanceFlow.emit(
                        dataPage.pedalPowerDistribution.percentage.toLong()
                    )
                }
            }

            is PowerDataPage13TorqueEffectivenessPedalSmoothness -> {
                scope.launch {
                    _torqueEffectivenessFlow.emit(
                        AntplusTorqueEffectivenessData(
                            dataPage.leftTorqueEffectiveness.toLong(),
                            dataPage.rightTorqueEffectiveness.toLong()
                        )
                    )
                    _pedalSmoothnessFlow.emit(
                        AntplusPedalSmoothnessData(
                            dataPage.isCombinedPedalSmoothness,
                            dataPage.leftPedalSmoothness?.toLong(),
                            dataPage.rightPedalSmoothness?.toLong(),
                            dataPage.combinedPedalSmoothness?.toLong(),
                        )
                    )
                }
            }

            is PowerDataPageE0RightForceAngle -> {
                scope.launch {
                    _rightForceAngleFlow.emit(
                        AntplusForceAngleData(
                            dataPage.startAngle.toLong(),
                            dataPage.endAngle.toLong(),
                            dataPage.startPeakAngle.toLong(),
                            dataPage.endPeakAngle.toLong(),
                            dataPage.averageTorgue.toLong()
                        )
                    )
                }
            }

            is PowerDataPageE1LeftForceAngle -> {
                scope.launch {
                    _leftForceAngleFlow.emit(
                        AntplusForceAngleData(
                            dataPage.startAngle.toLong(),
                            dataPage.endAngle.toLong(),
                            dataPage.startPeakAngle.toLong(),
                            dataPage.endPeakAngle.toLong(),
                            dataPage.averageTorgue.toLong()
                        )
                    )
                }
            }

            is PowerDataPageE2PedalPosition -> {
                scope.launch {
                    if (dataPage.riderPosition != null) {
                        _riderPositionFlow.emit(
                            AntplusRiderPosition.ofRaw(dataPage.riderPosition.value)!!
                        )
                    }
                    if (_advancedCapabilities?.isPCOEnabled == true) {
                        _pcoFlow.emit(
                            AntplusPCOData(
                                dataPage.rightPCO.toLong(),
                                dataPage.leftPCO.toLong(),
                                dataPage.cadence.toLong()
                            )
                        )
                    }
                }
            }

            is PowerDataPage14TorqueBarycenter -> {
                scope.launch {
                    _torqueBarycenterAngleFlow.emit(
                        dataPage.torqueBarycenterAngle.toLong()
                    )
                }

            }

            is DataPage52BatteryStatus -> {
                scope.launch {
                    batteryStatusFlow.emit(
                        AntplusBatteryStatus.ofRaw(dataPage.batteryStatus.value)
                            ?: AntplusBatteryStatus.INVALID
                    )
                }
            }

            is PowerDataPage02GetSetParameters -> {
                log(
                    _TAG,
                    AntplusLogLevel.INFO,
                    "(handleConnectedDataPage): PowerDataPage02GetSetParameters " +
                            "sub page ${dataPage.subPage}"
                )
                when (val subPage = dataPage.subPage) {
                    is PowerDataSubPage01CrankParameters -> {
                        scope.launch {
                            _crankLengthInMmFlow.emit(subPage.crankLengthInMillimeters)
                        }
                    }

                    is PowerDataSubPageFEAdvancedCapabilities2 -> {
                        _advancedCapabilities = subPage
//                        val deviceNumber = _deviceNumber!!;
//                        // if 8 Hertz transmission is enabled and current connection transmits
//                        // at 4 Hertz, switch transmission to 8 Hertz
//                        if (_powerChannelPeriod == PowerChannelPeriod.PERIOD4HERTZ &&
//                            subPage.is8HertzEnabled
//                        ) {
//                            connect(
//                                deviceNumber,
//                                PowerChannelPeriod.PERIOD8HERTZ
//                            )
//                        }
//                        // if 8 Hertz transmission is disabled and current connection transmits
//                        // at 8 Hertz, switch transmission to 4 Hertz
//                        else if (_powerChannelPeriod == PowerChannelPeriod.PERIOD8HERTZ &&
//                            !subPage.is8HertzEnabled
//                        ) {
//                            connect(
//                                deviceNumber,
//                                PowerChannelPeriod.PERIOD4HERTZ
//                            )
//                        }
                        scope.launch {
                            _advancedCapabilitiesFlow.emit(
                                AntplusAdvancedCapabilitiesData(
                                    is4HertzEnabled = subPage.is4HertzEnabled,
                                    is4HertzSupported = subPage.is4HertzSupported,
                                    is8HertzEnabled = subPage.is8HertzEnabled,
                                    is8HertzSupported = subPage.is8HertzSupported,
                                    powerPhaseEnabled = subPage.isPowerPhaseEnabled,
                                    powerPhaseSupported = subPage.isPowerPhaseSupported,
                                    pcoEnabled = subPage.isPCOEnabled,
                                    pcoSupported = subPage.isPCOSupported,
                                    riderPositionEnabled = subPage.isRiderPositionEnabled,
                                    riderPositionSupported = subPage.isRiderPositionSupported,
                                    torqueBarycenterEnabled = subPage.isTorqueBarycenterEnabled,
                                    torqueBarycenterSupported = subPage.isTorqueBarycenterSupported
                                )
                            )
                        }
                    }
                }
            }
        }
    }

    override fun requestCrankLengthInMm() {
        log(_TAG, AntplusLogLevel.INFO, "<requestCrankLengthInMm>")
        sendDataPage(
            DataPage46Request(
                2,
                false,
                false,
                0x02,
                0x01.toByte()
            )
        )
    }

    override fun setCrankLengthInMm(crankLengthInMm: Double) {
        log(_TAG, AntplusLogLevel.INFO, "<setCrankLengthInMm>: $crankLengthInMm")
        sendDataPage(
            PowerDataPage02GetSetParameters(
                PowerDataSubPage01CrankParameters(crankLengthInMm)
            )
        )
        requestCrankLengthInMm()
    }

    override fun requestAdvancedCapabilities() {
        log(_TAG, AntplusLogLevel.INFO, "<requestAdvancedCapabilities>")
        sendDataPage(
            DataPage46Request(
                2,
                false,
                false,
                0x02,
                0xFE.toByte()
            )
        )
    }

    override fun setAdvancedCapabilities(
        enable8Hertz: Boolean?,
        enablePowerPhase: Boolean?,
        enablePCO: Boolean?,
        enableRiderPosition: Boolean?,
        enableTorqueBarycenter: Boolean?
    ) {
        log(
            _TAG,
            AntplusLogLevel.INFO,
            "<setAdvancedCapabilities>: enable8Hertz $enable8Hertz " +
                    "enablePowerPhase $enablePowerPhase enablePCO $enablePCO " +
                    "enableRiderPosition $enableRiderPosition " +
                    "enableTorqueBarycenter $enableTorqueBarycenter"
        )
        sendDataPage(
            PowerDataPage02GetSetParameters(
                PowerDataSubPageFEAdvancedCapabilities2(
                    enable8Hertz,
                    enablePowerPhase,
                    enablePCO,
                    enableRiderPosition,
                    enableTorqueBarycenter
                )
            )
        )
        requestAdvancedCapabilities()
    }
}