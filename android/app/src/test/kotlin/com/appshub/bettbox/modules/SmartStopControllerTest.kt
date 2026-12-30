package com.appshub.bettbox.modules

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SmartStopControllerTest {
    private val mobile = SmartStopNetwork(1, cellular = true)
    private val office = SmartStopNetwork(2, false, listOf("192.168.1.8"), listOf("192.168.1.1"))
    private var state = SmartStopState(office, "Cellular,Gateway:192.168.50.1", true, null)
    private val actions = mutableListOf<String>()

    private fun controller(start: suspend () -> Boolean) = SmartStopController(
        read = { state },
        stop = {
            actions.add("stop")
            state = state.copy(suspended = true)
        },
        resume = {
            actions.add("resume")
            if (start()) state = state.copy(suspended = false)
        },
    )

    @Test
    fun queuedCheckReadsLatestNetwork() = runBlocking {
        val controller = controller { true }
        val check = launch { controller.check() }
        state = state.copy(network = mobile)
        check.join()
        assertTrue(actions.isEmpty())
    }

    @Test
    fun switchingBackToMobileWhileStartingEndsSuspended() = runBlocking {
        val start = CompletableDeferred<Boolean>()
        val controller = controller { start.await() }
        val first = launch(start = CoroutineStart.UNDISPATCHED) { controller.check() }
        state = state.copy(network = mobile)
        val second = launch(start = CoroutineStart.UNDISPATCHED) { controller.check() }
        assertFalse(second.isCompleted)
        start.complete(true)
        first.join()
        second.join()
        assertEquals(listOf("resume", "stop"), actions)
        assertTrue(state.suspended)
    }

    @Test
    fun failedResumeCanRetryOnNextEligibleNetwork() = runBlocking {
        val controller = controller { actions.size == 2 }
        controller.check()
        assertTrue(state.suspended)
        state = state.copy(network = mobile)
        controller.check()
        assertEquals(listOf("resume"), actions)
        state = state.copy(network = office)
        controller.check()
        assertFalse(state.suspended)
        assertEquals(listOf("resume", "resume"), actions)
    }

    @Test
    fun manualStopDuringFailedResumeStaysStopped() = runBlocking {
        val controller = controller {
            state = state.copy(suspended = false)
            false
        }
        controller.check()
        controller.check()
        assertEquals(listOf("resume"), actions)
        assertFalse(state.suspended)
    }
}
