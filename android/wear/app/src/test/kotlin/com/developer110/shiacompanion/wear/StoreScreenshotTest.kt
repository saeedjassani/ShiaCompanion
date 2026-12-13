package com.developer110.shiacompanion.wear

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.test.hasScrollToIndexAction
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performScrollToIndex
import androidx.wear.compose.material3.AppScaffold
import com.developer110.shiacompanion.wear.counter.CountFeedback
import com.developer110.shiacompanion.wear.counter.CounterState
import com.developer110.shiacompanion.wear.ui.CalendarScreen
import com.developer110.shiacompanion.wear.ui.CounterScreen
import com.developer110.shiacompanion.wear.ui.HomeScreen
import com.developer110.shiacompanion.wear.ui.LocalWearClock
import com.developer110.shiacompanion.wear.ui.LocalZone
import com.developer110.shiacompanion.wear.ui.ShiaCompanionTheme
import com.developer110.shiacompanion.wear.ui.WearClock
import com.github.takahirom.roborazzi.RoborazziOptions
import com.github.takahirom.roborazzi.RoborazziTaskType
import com.github.takahirom.roborazzi.captureRoboImage
import java.io.File
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import org.robolectric.shadows.ShadowLog

/**
 * Square, unmasked Play Store screenshots of the watch app, at 4x density
 * (908x908), written to app/build/outputs/store-screenshots. The Play Wear OS
 * listing workflow (.github/workflows/play-wear-listing.yml) renders these and
 * uploads them as the listing's Wear OS screenshots, in file-name order.
 */
@RunWith(RobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(sdk = [35], qualifiers = "w227dp-h227dp-small-notlong-round-watch-xxxhdpi-keyshidden-nonav")
class StoreScreenshotTest {
    @get:Rule
    val compose = createComposeRule()

    private val snapshot = SampleSnapshot.snapshot()

    private fun shoot(name: String, scrollTo: Int? = null, content: @Composable () -> Unit) {
        RuntimeEnvironment.setQualifiers("w227dp-h227dp-small-notlong-round-watch-xxxhdpi-keyshidden-nonav")
        ShadowLog.stream = null
        compose.setContent {
            CompositionLocalProvider(
                LocalWearClock provides WearClock { SampleSnapshot.now },
                LocalZone provides SampleSnapshot.zone,
            ) {
                ShiaCompanionTheme {
                    Box(Modifier.fillMaxSize().background(Color.Black)) {
                        AppScaffold(timeText = {}) { content() }
                    }
                }
            }
        }
        if (scrollTo != null) compose.onNode(hasScrollToIndexAction()).performScrollToIndex(scrollTo)
        compose.waitForIdle()
        compose.onRoot().captureRoboImage(
            File("build/outputs/store-screenshots/$name.png"),
            RoborazziOptions(taskType = RoborazziTaskType.Record),
        )
    }

    @Test
    fun home() = shoot("1_home") {
        HomeScreen(snapshot, isRequesting = false, problem = null, onSync = {}, onOpenCalendar = {}, onOpenCounter = {})
    }

    @Test
    fun homeScrolled() = shoot("2_home_prayer_times", scrollTo = 4) {
        HomeScreen(snapshot, isRequesting = false, problem = null, onSync = {}, onOpenCalendar = {}, onOpenCounter = {})
    }

    @Test
    fun calendar() = shoot("3_calendar") { CalendarScreen(snapshot) }

    @Test
    fun calendarScrolled() = shoot("4_calendar_upcoming", scrollTo = 3) { CalendarScreen(snapshot) }

    @Test
    fun counter() = shoot("5_tasbeeh") {
        CounterScreen(CounterState(count = 21, target = 33), { CountFeedback.TICK }, { CountFeedback.RESET }, {})
    }
}
