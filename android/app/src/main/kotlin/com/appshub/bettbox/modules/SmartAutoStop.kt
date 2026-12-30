package com.appshub.bettbox.modules

import android.util.Log
import com.appshub.bettbox.ColdStart
import com.appshub.bettbox.GlobalState
import com.appshub.bettbox.plugins.VpnPlugin
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.concurrent.withLock

object SmartAutoStop {
    private const val TAG = "SmartAutoStop"

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val controller = SmartStopController(
        read = ::currentState,
        stop = VpnPlugin::handleSmartStop,
        resume = { ColdStart.vpnOptions()?.let { VpnPlugin.handleSmartResume(it) } },
    )

    fun check(defaultChanged: Boolean = false, delayMs: Long = 0L) {
        scope.launch {
            if (delayMs > 0) delay(delayMs)
            runCatching {
                if (!controller.check() && defaultChanged) VpnPlugin.handleQuickResponse()
            }.onFailure { Log.w(TAG, "Check failed: ${it.message}") }
        }
    }

    private fun currentState(): SmartStopState {
        val snapshot = ColdStart.snapshot()
        val rules = if (snapshot?.smartAutoStop == true) snapshot.smartAutoStopNetworks else ""
        val network = if (rules.isNotEmpty()) VpnPlugin.smartStopNetwork() else null
        return GlobalState.runLock.withLock {
            val override = GlobalState.smartStopOverride
            if (override != null && (rules.isEmpty() || network != null && network.handle != override)) {
                GlobalState.smartStopOverride = null
            }
            SmartStopState(network, rules, GlobalState.isSmartStopped, GlobalState.smartStopOverride)
        }
    }
}
