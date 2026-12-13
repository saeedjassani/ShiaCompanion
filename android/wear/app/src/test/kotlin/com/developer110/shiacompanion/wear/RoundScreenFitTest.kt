package com.developer110.shiacompanion.wear

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.hasScrollToIndexAction
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performSemanticsAction
import androidx.wear.compose.material3.AppScaffold
import com.developer110.shiacompanion.wear.data.SyncProblem
import com.developer110.shiacompanion.wear.data.WatchSnapshot
import com.developer110.shiacompanion.wear.ui.CalendarScreen
import com.developer110.shiacompanion.wear.ui.HomeScreen
import com.developer110.shiacompanion.wear.ui.LocalWearClock
import com.developer110.shiacompanion.wear.ui.LocalZone
import com.developer110.shiacompanion.wear.ui.ShiaCompanionTheme
import com.developer110.shiacompanion.wear.ui.WearClock
import com.github.takahirom.roborazzi.RoborazziOptions
import com.github.takahirom.roborazzi.RoborazziTaskType
import com.github.takahirom.roborazzi.captureRoboImage
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import java.io.File
import kotlin.math.abs
import kotlin.math.hypot
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.ParameterizedRobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import org.robolectric.shadows.ShadowLog

/**
 * Play's Wear OS review rejects an app when "text or controls are cut off by
 * the screen edges" of a round watch, at any point while scrolling. It
 * rejected 100146 and 100147 for list rows that ran past the circle near the
 * top and bottom (the hijri date line on home, event cards in the calendar).
 *
 * This draws each scrolling screen on a square canvas with no round mask,
 * scrolls it from top to bottom a little at a time, and fails if any frame
 * paints anything outside the circle a round watch would show: whatever is
 * there is what the bezel would cut off.
 */
@RunWith(ParameterizedRobolectricTestRunner::class)
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@Config(sdk = [35])
class RoundScreenFitTest(private val device: Device) {
    enum class Device(val qualifiers: String) {
        SMALL_ROUND("w192dp-h192dp-small-notlong-round-watch-xhdpi-keyshidden-nonav"),
        LARGE_ROUND("w227dp-h227dp-small-notlong-round-watch-xhdpi-keyshidden-nonav"),
        LARGE_ROUND_URDU("ur-w227dp-h227dp-small-notlong-round-watch-xhdpi-keyshidden-nonav"),
    }

    companion object {
        @JvmStatic
        @ParameterizedRobolectricTestRunner.Parameters(name = "{0}")
        fun devices() = Device.entries.map { arrayOf<Any>(it) }

        /** How far each step scrolls, as a share of the screen's height. */
        private const val STEP = 0.04f

        /** Steps after which a list that still moves is taken to be endless. */
        private const val MAX_STEPS = 120

        /**
         * A pixel counts as drawn when a channel differs from the background
         * by more than this; anti-aliasing and items faded nearly to nothing
         * stay under it.
         */
        private const val THRESHOLD = 40

        /** Anti-aliasing at the circle's own edge, in pixels. */
        private const val EDGE_TOLERANCE = 1.5
    }

    @get:Rule
    val compose = createComposeRule()

    private val urdu get() = device == Device.LARGE_ROUND_URDU

    /** Today's date line as long as the one Play's reviewer saw cut off. */
    private val snapshot
        get() = SampleSnapshot.snapshot(
            if (urdu) SampleSnapshot.urdu else SampleSnapshot.Names(),
            firstMonth = "Jumada al-Akhirah",
        )

    @Test
    fun home() = assertFitsWhileScrolling("home") {
        HomeScreen(snapshot, isRequesting = false, problem = null, onSync = {}, onOpenCalendar = {}, onOpenCounter = {})
    }

    @Test
    fun homeWithProblem() = assertFitsWhileScrolling("home_problem") {
        HomeScreen(
            snapshot,
            isRequesting = false,
            problem = SyncProblem.PHONE_APP_MISSING,
            onSync = {},
            onOpenCalendar = {},
            onOpenCounter = {},
        )
    }

    @Test
    fun homeWaitingForPhone() = assertFitsWhileScrolling("home_waiting_for_phone") {
        HomeScreen(
            WatchSnapshot.EMPTY,
            isRequesting = false,
            problem = SyncProblem.UNREACHABLE,
            onSync = {},
            onOpenCalendar = {},
            onOpenCounter = {},
        )
    }

    @Test
    fun homeNeedsLocation() = assertFitsWhileScrolling("home_needs_location") {
        HomeScreen(SampleSnapshot.noLocation, isRequesting = true, problem = null, onSync = {}, onOpenCalendar = {}, onOpenCounter = {})
    }

    @Test
    fun calendar() = assertFitsWhileScrolling("calendar") { CalendarScreen(snapshot) }

    @Test
    fun calendarNotSynced() = assertFitsWhileScrolling("calendar_not_synced") { CalendarScreen(WatchSnapshot.EMPTY) }

    private fun assertFitsWhileScrolling(name: String, content: @Composable () -> Unit) {
        RuntimeEnvironment.setQualifiers(device.qualifiers)
        ShadowLog.stream = null
        compose.setContent {
            CompositionLocalProvider(
                LocalWearClock provides WearClock { SampleSnapshot.now },
                LocalZone provides SampleSnapshot.zone,
            ) {
                ShiaCompanionTheme {
                    // Square and unmasked, unlike ScreenshotTest: what lands
                    // outside the circle has to stay visible to be caught.
                    Box(Modifier.fillMaxSize().background(Color.Black)) {
                        AppScaffold(timeText = {}) { content() }
                    }
                }
            }
        }

        val failures = mutableListOf<String>()
        val list = compose.onNode(hasScrollToIndexAction())
        val dir = File("build/outputs/round-fit/${device.name.lowercase()}").apply { mkdirs() }
        var previous: Bitmap? = null
        for (step in 0..MAX_STEPS) {
            compose.waitForIdle()
            val file = File(dir, "$name-$step.png")
            // Recorded whatever Roborazzi's mode, so the frame is on disk to read.
            compose.onRoot().captureRoboImage(file, RoborazziOptions(taskType = RoborazziTaskType.Record))
            val pixels = BitmapFactory.decodeFile(file.path)
            if (previous != null && samePixels(previous, pixels)) {
                file.delete()
                break
            }
            val where = outside(pixels)
            if (where != null) failures += "frame $step: $where" else file.delete()
            previous = pixels
            list.performSemanticsAction(SemanticsActions.ScrollBy) { it(0f, pixels.height * STEP) }
        }

        assertTrue(
            "${device.name} $name draws past the round screen's edge " +
                "(frames kept in app/build/outputs/round-fit):\n" + failures.joinToString("\n"),
            failures.isEmpty(),
        )
    }

    /** Where pixels outside the circle were drawn, or null when none were. */
    private fun outside(pixels: Bitmap): String? {
        val background = pixels.getPixel(0, 0)
        val cx = pixels.width / 2.0
        val cy = pixels.height / 2.0
        val radius = minOf(pixels.width, pixels.height) / 2.0 + EDGE_TOLERANCE
        var count = 0
        var top = Int.MAX_VALUE
        var bottom = -1
        for (y in 0 until pixels.height) {
            for (x in 0 until pixels.width) {
                if (hypot(x + 0.5 - cx, y + 0.5 - cy) <= radius) continue
                if (!differs(pixels.getPixel(x, y), background)) continue
                count++
                top = minOf(top, y)
                bottom = maxOf(bottom, y)
            }
        }
        return if (count == 0) null else "$count pixels outside the circle, rows $top-$bottom of ${pixels.height}"
    }

    /** Whether two ARGB pixels differ by more than [THRESHOLD] in any colour channel. */
    private fun differs(a: Int, b: Int): Boolean =
        (0..16 step 8).any { shift -> abs((a shr shift and 0xFF) - (b shr shift and 0xFF)) > THRESHOLD }

    private fun samePixels(a: Bitmap, b: Bitmap): Boolean {
        if (a.width != b.width || a.height != b.height) return false
        for (y in 0 until a.height step 2) {
            for (x in 0 until a.width step 2) {
                if (a.getPixel(x, y) != b.getPixel(x, y)) return false
            }
        }
        return true
    }
}
