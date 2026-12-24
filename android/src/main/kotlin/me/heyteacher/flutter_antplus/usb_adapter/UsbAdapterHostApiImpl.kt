package me.heyteacher.flutter_antplus.usb_adapter

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.launch
import me.heyteacher.flutter_antplus.usb_adapter.pigeons.AntplusUsbAdapterState
import me.heyteacher.flutter_antplus.usb_adapter.pigeons.UsbAdapterHostApi

class UsbAdapterHostApiImpl : UsbAdapterHostApi {
    private val _flow = MutableSharedFlow<AntplusUsbAdapterState>(replay = 0)
    private val _scope = CoroutineScope(Dispatchers.IO + SupervisorJob())

    /**
     * Emits an Usb Adapter State event to the Flutter side
     * @param antplusUsbAdapterState the Usb Adapter State
     */
    fun emit(antplusUsbAdapterState: AntplusUsbAdapterState) {
        _scope.launch {
            _flow.emit(antplusUsbAdapterState)
        }
    }

    override fun onUsbAdapterStateChange(): Flow<AntplusUsbAdapterState> {
        return _flow
    }

}
