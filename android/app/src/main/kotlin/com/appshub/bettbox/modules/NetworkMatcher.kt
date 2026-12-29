package com.appshub.bettbox.modules

internal data class SmartStopNetwork(
    val handle: Long,
    val cellular: Boolean,
    val ips: List<String> = emptyList(),
    val gateways: List<String> = emptyList(),
)

internal object NetworkMatcher {
    private const val GATEWAY_PREFIX = "gateway:"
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

    private fun matches(network: SmartStopNetwork, target: String): Boolean {
        if (target.equals("Cellular", ignoreCase = true)) return network.cellular
        if (network.cellular) return false
        if (target.startsWith(GATEWAY_PREFIX, ignoreCase = true)) {
            val gateway = target.substring(GATEWAY_PREFIX.length).trim()
            return network.gateways.any { matchRule(it, gateway) }
        }
        return network.ips.any { matchRule(it, target) }
    }

    // A connect exception wins over a broader stop range, regardless of list order.
    fun shouldStop(
        network: SmartStopNetwork?,
        rules: String,
        suspended: Boolean = false,
        overrideHandle: Long? = null,
    ): Boolean {
        if (rules.isEmpty()) return false
        if (network == null) return suspended
        if (network.handle == overrideHandle) return false

        var stop = false
        for (entry in rules.split(',')) {
            val rule = entry.trim()
            val connect = rule.startsWith("Connect:", ignoreCase = true)
            val target = if (connect) rule.substringAfter(':').trim() else rule
            if (!matches(network, target)) continue
            if (connect) return false
            stop = true
        }
        return stop
    }
}
