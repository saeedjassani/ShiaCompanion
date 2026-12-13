package com.developer110.shiacompanion.azan

import org.junit.Assert.assertEquals
import org.junit.Test

class AzanRecoveryRulesTest {
    @Test
    fun `resumes the bundled Azan after an error part-way through`() {
        assertEquals(AzanRecovery.RESUME, AzanRecoveryRules.decide(usingCustomFile = false, positionMillis = 22_000L, recoveries = 0))
    }

    @Test
    fun `retries the bundled Azan that failed at its very start`() {
        assertEquals(AzanRecovery.RESUME, AzanRecoveryRules.decide(usingCustomFile = false, positionMillis = 0L, recoveries = 0))
    }

    @Test
    fun `resumes a custom file that had been playing`() {
        assertEquals(AzanRecovery.RESUME, AzanRecoveryRules.decide(usingCustomFile = true, positionMillis = 5_000L, recoveries = 1))
    }

    @Test
    fun `falls back to the bundled Azan when a custom file never played`() {
        assertEquals(AzanRecovery.BUNDLED, AzanRecoveryRules.decide(usingCustomFile = true, positionMillis = 0L, recoveries = 0))
    }

    @Test
    fun `gives up after the limit`() {
        val limit = AzanRecoveryRules.MAX_RECOVERIES
        assertEquals(AzanRecovery.RESUME, AzanRecoveryRules.decide(usingCustomFile = false, positionMillis = 60_000L, recoveries = limit - 1))
        assertEquals(AzanRecovery.GIVE_UP, AzanRecoveryRules.decide(usingCustomFile = false, positionMillis = 60_000L, recoveries = limit))
    }
}
