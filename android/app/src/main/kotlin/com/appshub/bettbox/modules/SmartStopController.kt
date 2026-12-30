package com.appshub.bettbox.modules

import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock

internal data class SmartStopState(
    val network: SmartStopNetwork?,
    val rules: String,
    val suspended: Boolean,
    val overrideHandle: Long?,
)

internal class SmartStopController(
    private val read: () -> SmartStopState,
    private val stop: () -> Unit,
    private val resume: suspend () -> Unit,
) {
    private val lock = Mutex()

    // Read after acquiring the lock. A queued callback must act on the current upstream,
    // and the next check must see the result of the entire start attempt.
    suspend fun check(): Boolean = lock.withLock {
        val (network, rules, suspended, overrideHandle) = read()
        val shouldStop = NetworkMatcher.shouldStop(network, rules, suspended, overrideHandle)
        if (shouldStop == suspended) return@withLock false
        if (shouldStop) stop() else resume()
        true
    }
}
