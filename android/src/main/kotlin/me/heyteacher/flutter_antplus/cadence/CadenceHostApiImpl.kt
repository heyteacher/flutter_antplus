package me.heyteacher.flutter_antplus.cadence

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import be.glever.ant.channel.AntChannel
import be.glever.antplus.common.datapage.AbstractAntPlusDataPage
import be.glever.antplus.common.datapage.registry.AbstractDataPageRegistry
import be.glever.antplus.speedcadence.CadenceChannel
import be.glever.antplus.speedcadence.datapage.AbstractSpeedCadenceDataPage
import be.glever.antplus.speedcadence.datapage.SpeedAndCadenceDataPageRegistry
import be.glever.antplus.speedcadence.datapage.background.SpeedCadenceDataPage02ManufacturerInformation
import be.glever.antplus.speedcadence.datapage.background.SpeedCadenceDataPage04BatteryStatus
import be.glever.antplus.speedcadence.datapage.main.SpeedCadenceDataPage00Default
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.launch
import me.heyteacher.flutter_antplus.AbstractHostApi
import me.heyteacher.flutter_antplus.cadence.pigeons.CadenceHostApi
import me.heyteacher.flutter_antplus.device.pigeons.AntplusBatteryStatus
import me.heyteacher.flutter_antplus.device.pigeons.AntplusDevice
import me.heyteacher.flutter_antplus.device.pigeons.AntplusDeviceType
import me.heyteacher.flutter_antplus.logging.LoggingHostApiImpl
import me.heyteacher.flutter_antplus.logging.pigeons.AntplusLogLevel
import me.heyteacher.flutter_antplus.usb_adapter.UsbAdapterHostApiImpl
import me.heyteacher.flutter_antplus.usb_adapter.UsbAntplusAdapterManager

/**
 * Android implementation of the [me.heyteacher.flutter_antplus.heartrate.pigeons.HeartrateHostApi] Pigeon interface.
 *
 * Manages scanning, connection, and cadence data subscriptions for an ANT+ Cadence and Speed devices.
 *
 * Listen and forward to Flutter of:
 * - scan results
 * - device state
 * - battery status
 * - cadence in rpm
 *
 * @param binaryMessenger the Flutter binary messenger for Pigeon channel registration
 */
class CadenceHostApiImpl(
    binaryMessenger: BinaryMessenger,
    context: Context,
    loggingHostApi: LoggingHostApiImpl,
    usbAdapterHostApi: UsbAdapterHostApiImpl
) : AbstractHostApi(
    binaryMessenger,
    context,
    loggingHostApi,
    usbAdapterHostApi
), CadenceHostApi {

    companion object {
        private val _TAG: String = CadenceHostApiImpl::class.java.simpleName
    }
    private val _cadenceFlow = MutableSharedFlow<Long>(replay = 0)

    private val _speedAndCadenceDataPageRegistry: SpeedAndCadenceDataPageRegistry =
        SpeedAndCadenceDataPageRegistry()
    private var _prevRevCount = 0
    private var _prevEventTime = 0L
    private var _cycles = 0

    init {
        CadenceHostApi.setUp(binaryMessenger, this)
    }

    override fun onCadenceData(): Flow<Long> {
        return _cadenceFlow.asSharedFlow()
    }
    override fun deviceType(): AntplusDeviceType { return AntplusDeviceType.CADENCE }

    override fun dataRegistry(): AbstractDataPageRegistry { return _speedAndCadenceDataPageRegistry }

    override fun deviceChannel(deviceNumber: Long?): AntChannel {
        return CadenceChannel(
            UsbAntplusAdapterManager.getInstance().getAntplusUsbAdapter(),
            deviceNumber
        )
    }

    override fun handleScanDataPage(dataPage: AbstractAntPlusDataPage) {
        if (dataPage is SpeedCadenceDataPage02ManufacturerInformation) {
            Handler(Looper.getMainLooper()).post {
                log(
                    _TAG,
                    AntplusLogLevel.INFO,
                    "(handleScanDataPage): found device ${dataPage.deviceNumber} " +
                            "(${dataPage.deviceNumberAsString})"
                )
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
    }

    override fun handleConnectedDataPage(dataPage: AbstractAntPlusDataPage) {
        when(dataPage) {
            is SpeedCadenceDataPage00Default -> {
                scope.launch { _cadenceFlow.emit(calcCadence(dataPage))
                }
            }
            is SpeedCadenceDataPage04BatteryStatus -> {
                scope.launch { batteryStatusFlow.emit(
                        AntplusBatteryStatus.ofRaw(dataPage.batteryVoltageDescription.value)
                            ?: AntplusBatteryStatus.INVALID
                    )
                    Log.d(_TAG, "batteryVoltageDescription ${dataPage.batteryVoltageDescription}")
                }
            }
        }
    }

    override fun connect(deviceNumber: Long) {
        _prevEventTime = 0
        _prevRevCount = 0
        _cycles = 0
        super.connect(deviceNumber)
    }

    private fun calcCadence(dataPage: AbstractSpeedCadenceDataPage): Long {
        var currRevCount = dataPage.cumulativeRevolutions
        // no new value, return 0
        if (currRevCount == _prevRevCount) return 0
        // cycle end, add 256 and increment cycles count
        if (currRevCount < _prevRevCount) {
            _cycles++
            currRevCount += (_cycles * 256)
        }
        val currEventTime = dataPage.eventTime
        // no new current time, return 0
        if (currEventTime <= _prevEventTime) return 0
        if (_prevEventTime == 0L) return 0
        val cadence =
            (1000 * 60 * ((currRevCount - _prevRevCount) / (currEventTime - _prevEventTime).toDouble())).toLong()
        _prevRevCount = currRevCount
        _prevEventTime = currEventTime
        return cadence
    }
}