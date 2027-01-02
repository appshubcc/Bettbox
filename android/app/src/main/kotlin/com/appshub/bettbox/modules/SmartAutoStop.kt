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
    private var overrideNetwork: String? = null

    fun check(defaultChanged: Boolean = false, delayMs: Long = 0L) {
        scope.launch {
            if (delayMs > 0) delay(delayMs)
            runCatching { lock.withLock { evaluate(defaultChanged) } }
                .onFailure { Log.w(TAG, "Check failed: ${it.message}") }
        }
    }

    private suspend fun evaluate(defaultChanged: Boolean) {
        val snapshot = ColdStart.snapshot()
        val networks = if (snapshot?.smartAutoStop == true) snapshot.smartAutoStopNetworks else ""
        val isSmartStopped = GlobalState.isSmartStopped
        val cellular = NetworkMatcher.matchCellular(
            networks,
            VpnPlugin::isCellularUpstream,
            VpnPlugin::activeDataSlotIndex,
        )
        val ips = if (cellular == null) VpnPlugin.getLocalIpAddresses() else emptyList()
        val gateways = if (cellular == null) VpnPlugin.getLocalGateways() else emptyList()
        if (GlobalState.smartStopOverride) {
            val network = cellular?.networkKey ?: NetworkMatcher.networkKey(ips)
            if (overrideNetwork == null) overrideNetwork = network
            if (networks.isEmpty() || overrideNetwork != network) {
                overrideNetwork = null
                GlobalState.smartStopOverride = false
            }
        } else {
            overrideNetwork = null
        }
        var shouldStop = false
        if (networks.isNotEmpty()) {
            if (cellular != null) {
                shouldStop = overrideNetwork == null && cellular.matches
            } else if (ips.isNotEmpty() || gateways.isNotEmpty()) {
                shouldStop = overrideNetwork == null &&
                    NetworkMatcher.shouldStop(ips, gateways, networks)
            } else if (!VpnPlugin.hasPhysicalNetwork()) {
                shouldStop = isSmartStopped
            }
        }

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

object NetworkMatcher {
    private const val GATEWAY_PREFIX = "gateway:"
    private const val CELLULAR = "cellular"
    private val octetPattern = Regex("^\\d{1,3}$")
    private val prefixPattern = Regex("^\\d{1,2}$")

    private fun parseIPv4(ip: String): Long? {
        val parts = ip.trim().split('.')
        if (parts.size != 4) return null
        var result = 0L
        for (part in parts) {
            val trimmed = part.trim()
            if (!octetPattern.matches(trimmed)) return null
            val value = trimmed.toInt()
            if (value > 255) return null
            result = (result shl 8) or value.toLong()
        }
        return result
    }

    private fun mask(prefix: Int): Long =
        if (prefix == 0) 0L else (0xFFFFFFFFL shl (32 - prefix)) and 0xFFFFFFFFL

    private fun parseCIDR(cidr: String): Pair<Long, Int>? {
        val parts = cidr.trim().split('/')
        if (parts.size == 1) return parseIPv4(parts[0])?.let { it to 32 }
        if (parts.size != 2) return null
        val ip = parseIPv4(parts[0]) ?: return null
        val prefixText = parts[1].trim()
        if (!prefixPattern.matches(prefixText)) return null
        val prefix = prefixText.toInt()
        if (prefix > 32) return null
        return (ip and mask(prefix)) to prefix
    }

    private fun isIPInCIDR(ip: String, cidr: String): Boolean {
        val value = parseIPv4(ip) ?: return false
        val (network, prefix) = parseCIDR(cidr) ?: return false
        if (prefix == 0) return true
        return (value and mask(prefix)) == network
    }

    private fun matchRule(ip: String, rule: String): Boolean {
        val trimmed = rule.trim()
        if (trimmed.isEmpty()) return false
        if (trimmed.contains('/')) return isIPInCIDR(ip, trimmed)
        val value = parseIPv4(ip) ?: return false
        return value == parseIPv4(trimmed)
    }

    private fun gatewayTarget(rule: String): String? {
        val trimmed = rule.trim()
        if (!trimmed.lowercase().startsWith(GATEWAY_PREFIX)) return null
        return trimmed.substring(GATEWAY_PREFIX.length).trim()
    }

    private fun matchAny(ip: String, rules: String): Boolean {
        if (ip.isEmpty() || rules.isEmpty()) return false
        return rules.split(',').any { gatewayTarget(it) == null && matchRule(ip, it) }
    }

    private fun matchAnyGateway(gateway: String, rules: String): Boolean {
        if (gateway.isEmpty() || rules.isEmpty()) return false
        return rules.split(',').any { rule ->
            val target = gatewayTarget(rule)
            target != null && matchRule(gateway, target)
        }
    }

    fun shouldStop(ips: List<String>, gateways: List<String>, rules: String): Boolean =
        ips.any { matchAny(it, rules) } || gateways.any { matchAnyGateway(it, rules) }

    internal data class CellularMatch(val networkKey: String, val matches: Boolean)

    // A non-matching data SIM is still the upstream. Ignore standby LAN addresses.
    internal fun matchCellular(
        rules: String,
        isCellularUpstream: () -> Boolean,
        activeSlotIndex: () -> Int?,
    ): CellularMatch? {
        if (!rules.contains(CELLULAR, ignoreCase = true)) return null
        val targets = rules.split(',').map { it.trim().lowercase() }
        val anySlot = CELLULAR in targets
        if (!anySlot && "cellular:1" !in targets && "cellular:2" !in targets) return null
        if (!isCellularUpstream()) return null
        if (anySlot) return CellularMatch(CELLULAR, true)

        // Android indexes logical SIM slots from zero. The input uses SIM 1 and SIM 2.
        val index = activeSlotIndex() ?: return CellularMatch(CELLULAR, false)
        val key = "$CELLULAR:${index + 1}"
        return CellularMatch(key, key in targets)
    }

    fun networkKey(ips: List<String>): String = ips.toSet().sorted().joinToString(",")
}
