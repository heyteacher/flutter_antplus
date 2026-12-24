@file:Suppress("unused")

package me.heyteacher.flutter_antplus

import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import me.heyteacher.flutter_antplus.bikepower.BikePowerHostApiImpl
import me.heyteacher.flutter_antplus.cadence.CadenceHostApiImpl
import me.heyteacher.flutter_antplus.usb_adapter.UsbAntplusAdapterManager
import me.heyteacher.flutter_antplus.heartrate.HeartrateHostApiImpl
import me.heyteacher.flutter_antplus.logging.LoggingHostApiImpl
import me.heyteacher.flutter_antplus.logging.pigeons.LoggingHostApi
import me.heyteacher.flutter_antplus.usb_adapter.UsbAdapterHostApiImpl
import me.heyteacher.flutter_antplus.usb_adapter.pigeons.UsbAdapterHostApi

/**
 * The main Android plugin implementation for the ANT+ Flutter plugin.
 *
 * This class coordinates the plugin lifecycle, instantiates the host API implementations
 * for Heart Rate, Bike Power, and Cadence sensors, and manages the shared native log listeners.
 */
class AntplusFlutterPlugin : FlutterPlugin {
    private val _loggingHostApi: LoggingHostApiImpl = LoggingHostApiImpl()
    private var _usbAdapterHostApi: UsbAdapterHostApiImpl =
        UsbAdapterHostApiImpl()
    private lateinit var heartrateHostApiImpl: HeartrateHostApiImpl
    private lateinit var bikepowerHostApiImpl: BikePowerHostApiImpl
    private lateinit var cadenceHostApiImpl: CadenceHostApiImpl

    /**
     * Initializes the plugin resources and registers the Pigeon Host APIs
     * when the Flutter engine attaches to the Android application.
     */
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {

        try {// register listeners
            LoggingHostApi.setUp(
                flutterPluginBinding.binaryMessenger,
                _loggingHostApi
            )
            UsbAdapterHostApi.setUp(
                flutterPluginBinding.binaryMessenger,
                _usbAdapterHostApi
            )

            // instantiate host api implementation
            heartrateHostApiImpl = HeartrateHostApiImpl(
                flutterPluginBinding.binaryMessenger,
                flutterPluginBinding.applicationContext,
                _loggingHostApi,
                _usbAdapterHostApi
            )
            bikepowerHostApiImpl = BikePowerHostApiImpl(
                flutterPluginBinding.binaryMessenger,
                flutterPluginBinding.applicationContext,
                _loggingHostApi,
                _usbAdapterHostApi
            )
            cadenceHostApiImpl = CadenceHostApiImpl(
                flutterPluginBinding.binaryMessenger,
                flutterPluginBinding.applicationContext,
                _loggingHostApi,
                _usbAdapterHostApi
            )
            // initialize usb device manager listeners
            UsbAntplusAdapterManager.getInstance().initializeListeners(
                _loggingHostApi,
                _usbAdapterHostApi
            )
        } catch (t: Throwable) {
            Log.e("AntplusFlutterPlugin", "(onAttachedToEngine): error", t)
            throw t
        }
    }

    /**
     * Releases active subscriptions, connections, and closes all host APIs
     * when the Flutter engine detaches from the Android application.
     */
    override fun onDetachedFromEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        UsbAntplusAdapterManager.getInstance().close()
        heartrateHostApiImpl.close()
        bikepowerHostApiImpl.close()
        cadenceHostApiImpl.close()
    }
}