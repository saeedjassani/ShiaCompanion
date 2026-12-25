package com.developer110.shiacompanion.azan

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.Build
import android.os.Looper
import androidx.test.core.app.ApplicationProvider
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.android.controller.ServiceController
import org.robolectric.annotation.Config
import org.robolectric.shadows.ShadowMediaPlayer
import org.robolectric.shadows.util.DataSource
import java.io.File
import java.time.Duration

/**
 * Plays an Azan through the real service on every Android version the app
 * supports. Its foreground start, audio focus and notification channel each
 * use calls that newer versions brought in, so a missing version check would
 * crash the app at prayer time on the older ones only.
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36])
class AzanPlayerServiceTest {
    private val context: Context = ApplicationProvider.getApplicationContext()
    private val audio = context.getSystemService(AudioManager::class.java)
    private val file = File(context.cacheDir, "azan-test.mp3")
    private lateinit var controller: ServiceController<AzanPlayerService>
    private val service get() = controller.get()

    @Before
    fun setUp() {
        file.writeBytes(byteArrayOf(1))
        ShadowMediaPlayer.addMediaInfo(
            DataSource.toDataSource(file.path),
            ShadowMediaPlayer.MediaInfo(300_000, 0),
        )
        controller = Robolectric.buildService(AzanPlayerService::class.java).create()
    }

    @After
    fun tearDown() {
        controller.destroy()
    }

    private fun send(intent: Intent) {
        service.onStartCommand(intent, 0, 1)
        shadowOf(Looper.getMainLooper()).idleFor(Duration.ofMillis(200))
    }

    private fun play() = send(
        AzanPlayRequest("Fajr", "Fajr Azan is playing", "Fajr Azan is paused", file.path)
            .writeTo(Intent(AzanPlayerService.ACTION_PLAY)),
    )

    private fun act(action: String) = send(Intent(action))

    @Test
    fun `plays in the foreground, with its notification`() {
        play()

        assertEquals(AzanState(active = true, paused = false, prayerName = "Fajr"), AzanPlayerService.state())
        val shadow = shadowOf(service)
        assertFalse("stopped itself", shadow.isStoppedBySelf)
        val notification = shadow.lastForegroundNotification
        assertNotNull("never entered the foreground", notification)
        assertEquals("Fajr Azan is playing", shadowOf(notification).contentTitle)
        assertEquals("Pause and Stop", 2, notification.actions.size)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            assertNotNull(
                context.getSystemService(NotificationManager::class.java)
                    .getNotificationChannel(AzanPlayerService.CHANNEL_ID),
            )
        }
    }

    @Test
    fun `asks for audio focus, and gives it back`() {
        play()
        assertNotNull("never asked for focus", shadowOf(audio).lastAudioFocusRequest)

        act(AzanPlayerService.ACTION_STOP)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            assertNotNull(shadowOf(audio).lastAbandonedAudioFocusRequest)
        } else {
            assertEquals(service, shadowOf(audio).lastAbandonedAudioFocusListener)
        }
        assertTrue(shadowOf(service).isStoppedBySelf)
        assertEquals(AzanState.IDLE, AzanPlayerService.state())
    }

    @Test
    fun `pauses for a call and resumes after it`() {
        play()
        service.onAudioFocusChange(AudioManager.AUDIOFOCUS_LOSS_TRANSIENT)
        assertTrue(AzanPlayerService.state().paused)
        service.onAudioFocusChange(AudioManager.AUDIOFOCUS_GAIN)
        assertFalse(AzanPlayerService.state().paused)
    }

    @Test
    fun `pause and resume from the notification`() {
        play()
        act(AzanPlayerService.ACTION_PAUSE)
        assertTrue(AzanPlayerService.state().paused)
        act(AzanPlayerService.ACTION_RESUME)
        assertEquals(AzanState(active = true, paused = false, prayerName = "Fajr"), AzanPlayerService.state())
    }

    @Test
    fun `starting from an alarm starts the service`() {
        AzanPlayerService.play(
            context,
            AzanPlayRequest("Fajr", "Fajr Azan is playing", "Fajr Azan is paused", null),
            fromAlarm = true,
        )
        val started = shadowOf(context as android.app.Application).nextStartedService
        assertEquals(AzanPlayerService::class.java.name, started?.component?.className)
        assertNull(shadowOf(context as android.app.Application).nextStartedService)
    }
}
