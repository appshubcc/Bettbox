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
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

object SmartAutoStop {
    private const val TAG = "SmartAutoStop"

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val lock = Mutex()

    fun check(defaultChanged: Boolean = false, delayMs: Long = 0L) {
        scope.launch {
            if (delayMs > 0) delay(delayMs)
            runCatching { lock.withLock { evaluate(defaultChanged) } }
                .onFailure { Log.w(TAG, "Check failed: ${it.message}") }
        }
    }

    private fun evaluate(defaultChanged: Boolean) {
        val snapshot = ColdStart.snapshot()
        val networks = if (snapshot?.smartAutoStop == true) snapshot.smartAutoStopNetworks else ""
        val isSmartStopped = GlobalState.isSmartStopped
        val network = if (networks.isNotEmpty()) VpnPlugin.smartStopNetwork() else null

        // A manual resume applies to this upstream only, even when two networks share an IP.
        val override = GlobalState.smartStopOverride
        if (override != null && (networks.isEmpty() || network != null && network.handle != override)) {
            GlobalState.smartStopOverride = null
        }
        val shouldStop = NetworkMatcher.shouldStop(network, networks, isSmartStopped, override)

        if (shouldStop && !isSmartStopped) {
            if (VpnPlugin.getStatus()) {
                VpnPlugin.handleSmartStop()
                return
            }
        } else if (!shouldStop && isSmartStopped) {
            val options = ColdStart.vpnOptions() ?: return
            VpnPlugin.handleSmartResume(options)
            return
        }
        if (defaultChanged) {
            VpnPlugin.handleQuickResponse()
        }
    }
}
