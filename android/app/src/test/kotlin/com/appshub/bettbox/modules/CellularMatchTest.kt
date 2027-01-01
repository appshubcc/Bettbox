package com.appshub.bettbox.modules

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class CellularMatchTest {
    private val commute = "Gateway:192.168.50.1,Cellular:2"

    @Test
    fun usesOneBasedSlotNumbersAndChangesManualOverrideKey() {
        val first = NetworkMatcher.matchCellular(commute, { true }, { 0 })!!
        val second = NetworkMatcher.matchCellular(commute, { true }, { 1 })!!
        assertFalse(first.matches)
        assertTrue(second.matches)
        assertEquals("cellular:1", first.networkKey)
        assertEquals("cellular:2", second.networkKey)
        assertTrue(NetworkMatcher.matchCellular(" CELLULAR:1 ", { true }, { 0 })!!.matches)
    }

    @Test
    fun wifiUsesGatewayEvenWithStandbyMobileData() {
        assertNull(NetworkMatcher.matchCellular(commute, { false }, { error("Wi-Fi") }))
        assertTrue(NetworkMatcher.shouldStop(emptyList(), listOf("192.168.50.1"), commute))
        assertFalse(NetworkMatcher.shouldStop(emptyList(), listOf("192.168.1.1"), commute))
    }

    @Test
    fun unknownSlotMatchesOnlyUnqualifiedCellular() {
        assertFalse(NetworkMatcher.matchCellular(commute, { true }, { null })!!.matches)
        for (rules in listOf("Cellular", "cellular:2, CELLULAR ")) {
            assertTrue(NetworkMatcher.matchCellular(rules, { true }, { error("No slot needed") })!!.matches)
        }
    }

    @Test
    fun matchesEitherExplicitSlotInACommaList() {
        val rules = "Cellular:1, Gateway:192.168.50.1, cellular:2"
        for (index in 0..1) {
            assertTrue(NetworkMatcher.matchCellular(rules, { true }, { index })!!.matches)
        }
        assertFalse(NetworkMatcher.matchCellular(rules, { true }, { null })!!.matches)
    }

    @Test
    fun unrelatedOrMalformedRulesSkipTelephony() {
        for (rules in listOf("Gateway:192.168.1.1", "Cellular:0", "Cellular:3", "Cellular:SIM1")) {
            assertNull(NetworkMatcher.matchCellular(rules, { error("Not cellular") }, { error("No slot") }))
        }
    }
}
