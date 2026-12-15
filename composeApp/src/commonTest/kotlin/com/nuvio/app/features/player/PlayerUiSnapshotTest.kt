package com.nuvio.app.features.player

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals

class PlayerUiSnapshotTest {
    private val playing = PlayerPlaybackSnapshot(
        isLoading = false,
        isPlaying = true,
        durationMs = 60_000L,
        positionMs = 10_000L,
        bufferedPositionMs = 20_000L,
    )
    private val later = playing.copy(positionMs = 10_250L, bufferedPositionMs = 20_250L)

    @Test
    fun progressAloneDoesNotChangeTheUiSnapshot() {
        assertEquals(playing.forUi(keepProgress = false), later.forUi(keepProgress = false))
    }

    @Test
    fun otherChangesStillReachTheUi() {
        assertNotEquals(playing.forUi(false), later.copy(isPlaying = false).forUi(false))
        assertNotEquals(playing.forUi(false), later.copy(durationMs = 61_000L).forUi(false))
    }

    @Test
    fun progressIsKeptWhenNeededOrLoading() {
        assertEquals(later, later.forUi(keepProgress = true))
        val buffering = later.copy(isLoading = true)
        assertEquals(buffering, buffering.forUi(keepProgress = false))
    }
}
