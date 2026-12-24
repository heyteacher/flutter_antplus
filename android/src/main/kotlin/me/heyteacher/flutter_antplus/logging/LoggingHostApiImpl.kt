package me.heyteacher.flutter_antplus.logging

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.launch
import me.heyteacher.flutter_antplus.logging.pigeons.AntplusLogData
import me.heyteacher.flutter_antplus.logging.pigeons.LoggingHostApi

class LoggingHostApiImpl : LoggingHostApi {

    private val _flow = MutableSharedFlow<AntplusLogData>(replay = 0)
    private val _scope = CoroutineScope(Dispatchers.IO + SupervisorJob())

    override fun onLogData(): Flow<AntplusLogData> {
        return _flow
    }

    /**
     * Emits a log data event to the Flutter side
     * @param antplusLogData
     */
    fun emit(antplusLogData: AntplusLogData) {
        _scope.launch {
            _flow.emit(antplusLogData)
        }
    }

}
