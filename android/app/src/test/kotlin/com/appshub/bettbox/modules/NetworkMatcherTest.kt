package com.appshub.bettbox.modules

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class NetworkMatcherTest {
    private val home = SmartStopNetwork(1, false, listOf("192.168.50.9"), listOf("192.168.50.1"))
    private val mobile = SmartStopNetwork(2, true)
    private val office = SmartStopNetwork(3, false, listOf("192.168.1.9"), listOf("192.168.1.1"))

    @Test
    fun commute() {
        val rules = "Gateway:192.168.50.1,Cellular,Connect:Gateway:192.168.1.1"
        assertTrue(NetworkMatcher.shouldStop(home, rules))
        assertTrue(NetworkMatcher.shouldStop(mobile, rules))
        assertFalse(NetworkMatcher.shouldStop(office, rules))
    }

    @Test
    fun cellularDoesNotDependOnAnIPv4Address() {
        assertTrue(NetworkMatcher.shouldStop(mobile, " cellular "))
        assertFalse(NetworkMatcher.shouldStop(home, "Cellular"))
        assertFalse(NetworkMatcher.shouldStop(mobile, "0.0.0.0/0,Gateway:0.0.0.0/0"))
        assertFalse(NetworkMatcher.shouldStop(mobile, "Connect:Cellular"))
    }

    @Test
    fun connectExceptionOverridesBroaderSubnetInEitherOrder() {
        val subnet = "192.168.0.0/16"
        val exception = "Connect:Gateway:192.168.1.1"
        assertTrue(NetworkMatcher.shouldStop(home, "$subnet,$exception"))
        assertFalse(NetworkMatcher.shouldStop(office, "$subnet,$exception"))
        assertFalse(NetworkMatcher.shouldStop(office, "$exception,$subnet"))
    }

    @Test
    fun offlineKeepsSuspensionUntilRulesAreCleared() {
        assertTrue(NetworkMatcher.shouldStop(null, "Cellular", suspended = true))
        assertFalse(NetworkMatcher.shouldStop(null, "Cellular", suspended = false))
        assertFalse(NetworkMatcher.shouldStop(null, "", suspended = true))
    }

    @Test
    fun manualResumeAppliesOnlyToTheCurrentUpstream() {
        val rules = "Gateway:192.168.50.1,Cellular"
        assertFalse(NetworkMatcher.shouldStop(home, rules, overrideHandle = home.handle))
        assertTrue(NetworkMatcher.shouldStop(mobile, rules, overrideHandle = home.handle))
        assertTrue(NetworkMatcher.shouldStop(home.copy(handle = 4), rules, overrideHandle = home.handle))
    }

    @Test
    fun missingGatewayKeepsSuspensionUntilTheRouteArrives() {
        val rules = "Cellular,Gateway:192.168.50.1"
        val pending = SmartStopNetwork(1, false, ips = home.ips)
        assertTrue(NetworkMatcher.shouldStop(pending, rules, suspended = true))
        assertFalse(NetworkMatcher.shouldStop(pending, rules, suspended = false))
        assertTrue(NetworkMatcher.shouldStop(home, rules, suspended = true))
        assertFalse(NetworkMatcher.shouldStop(office, rules, suspended = true))
        assertFalse(NetworkMatcher.shouldStop(pending, "Cellular", suspended = true))
        val ipv6 = SmartStopNetwork(4, false, hasDefaultRoute = true)
        assertFalse(NetworkMatcher.shouldStop(ipv6, rules, suspended = true))
    }

    @Test
    fun waitingForConnectExceptionKeepsRunningVpn() {
        val rules = "192.168.0.0/16,Connect:Gateway:192.168.1.1"
        val pending = SmartStopNetwork(3, false, ips = office.ips)
        assertFalse(NetworkMatcher.shouldStop(pending, rules))
        assertFalse(NetworkMatcher.shouldStop(office, rules))
        assertTrue(NetworkMatcher.shouldStop(home, rules))
    }

    @Test
    fun legacyRulesDistinguishGatewayFromInterface() {
        assertTrue(NetworkMatcher.shouldStop(home, "10.1.1.1, Gateway:192.168.50.0/24"))
        assertFalse(NetworkMatcher.shouldStop(home, "192.168.50.1,Gateway:192.168.50.9"))
        assertFalse(NetworkMatcher.shouldStop(office, "Gateway:192.168.50.1"))
        assertFalse(NetworkMatcher.shouldStop(mobile, "Gateway:192.168.50.1"))
    }
}
