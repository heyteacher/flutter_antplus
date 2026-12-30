package me.heyteacher.flutter_antplus.heartrate

import android.content.Context
import android.util.Log
import be.glever.ant.channel.AntChannel
import be.glever.antplus.common.datapage.AbstractAntPlusDataPage
import be.glever.antplus.common.datapage.registry.AbstractDataPageRegistry
import be.glever.antplus.hrm.HRMChannel
import be.glever.antplus.hrm.datapage.HrmDataPageRegistry
import be.glever.antplus.hrm.datapage.background.HrmDataPage02ManufacturerInformation
import be.glever.antplus.hrm.datapage.background.HrmDataPage07BatteryStatus
import be.glever.antplus.hrm.datapage.main.HrmDataPage00Default
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.launch
import me.heyteacher.flutter_antplus.AbstractHostApi
import me.heyteacher.flutter_antplus.device.pigeons.AntplusBatteryStatus
import me.heyteacher.flutter_antplus.usb_adapter.UsbAntplusAdapterManager
import me.heyteacher.flutter_antplus.device.pigeons.AntplusDevice
import me.heyteacher.flutter_antplus.device.pigeons.AntplusDeviceType
import me.heyteacher.flutter_antplus.heartrate.pigeons.HeartrateHostApi
import me.heyteacher.flutter_antplus.logging.LoggingHostApiImpl
import me.heyteacher.flutter_antplus.usb_adapter.UsbAdapterHostApiImpl

/**
 * Android implementation of the [me.heyteacher.flutter_antplus.heartrate.pigeons.HeartrateHostApi] Pigeon interface.
 *
 * Manages scanning, connection, and heart rate data subscriptions for an ANT+ HRM devices.
 *
 * Listen and forward to Flutter of:
 * - scan result,
 * - device state
 * - battery status
 * - heart rate in bpm.
 *
 * @param binaryMessenger the Flutter binary messenger for Pigeon channel registration
 */
class HeartrateHostApiImpl(
    binaryMessenger: BinaryMessenger,
    context: Context,
    loggingHostApi: LoggingHostApiImpl,
    usbAdapterHostApi: UsbAdapterHostApiImpl
) : AbstractHostApi(
    binaryMessenger,
    context,
    loggingHostApi,
    usbAdapterHostApi
), HeartrateHostApi {

    private val _hrmDataPageRegistry: HrmDataPageRegistry = HrmDataPageRegistry()

    private val _heartrateFlow = MutableSharedFlow<Long>(replay = 0)

    companion object {
        private val _TAG: String = HeartrateHostApiImpl::class.java.simpleName
    }

    init {
        HeartrateHostApi.setUp(binaryMessenger, this)
    }

    override fun onHeartRateData(): Flow<Long> {
        return _heartrateFlow.asSharedFlow()
    }
    override fun deviceType(): AntplusDeviceType { return AntplusDeviceType.HEARTRATE }

    override fun dataRegistry(): AbstractDataPageRegistry { return _hrmDataPageRegistry }

    override fun deviceChannel(deviceNumber: Long?): AntChannel {
        return HRMChannel(
            UsbAntplusAdapterManager.getInstance().getAntplusUsbAdapter(),
            deviceNumber
        )
    }

    override fun handleScanDataPage(dataPage: AbstractAntPlusDataPage) {
        if (dataPage is HrmDataPage02ManufacturerInformation) {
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
            is HrmDataPage00Default -> {
                scope.launch {
                    _heartrateFlow.emit((dataPage.computedHeartRateInBpm.toLong()))
                }
            }
            is HrmDataPage07BatteryStatus -> {
                scope.launch {
                    batteryStatusFlow.emit(
                        AntplusBatteryStatus.ofRaw(dataPage.batteryVoltageDescription.value)
                            ?: AntplusBatteryStatus.INVALID
                    )
                    Log.d(_TAG, "batteryVoltageDescription ${dataPage.batteryVoltageDescription}")
                }
            }
        }
    }
}