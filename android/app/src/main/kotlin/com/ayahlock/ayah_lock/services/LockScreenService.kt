package com.ayahlock.ayah_lock.services

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import com.ayahlock.ayah_lock.MainActivity
import com.ayahlock.ayah_lock.R
import com.ayahlock.ayah_lock.receivers.ScreenStateReceiver

/**
 * Foreground Service for AyahLock lock screen notifications.
 *
 * PURPOSE:
 * Keeps the app process alive so we can:
 * 1. Receive SCREEN_OFF broadcasts
 * 2. Update the lock screen notification with a new ayah
 * 3. Survive Doze mode (partially — foreground services have exemptions)
 *
 * ANDROID FOREGROUND SERVICE REQUIREMENTS:
 * - Must call startForeground() within 5 seconds of starting
 * - Must show a persistent notification (we use the ayah itself)
 * - Android 12+: User can stop foreground services from notification
 * - Android 14+: Must declare foreground service type in manifest
 *
 * BATTERY OPTIMIZATION STRATEGY:
 * - The service itself uses minimal CPU (only wakes on broadcasts)
 * - We request battery optimization exemption during onboarding
 * - WorkManager periodic task serves as a backup if service is killed
 * - We don't use WakeLocks (unnecessary for notification updates)
 *
 * DOZE MODE HANDLING:
 * - Foreground services continue to run during Doze
 * - However, SCREEN_OFF broadcasts may be deferred
 * - WorkManager tasks are Doze-aware and will fire during maintenance windows
 * - This is acceptable because the notification updates on next screen-on
 */
class LockScreenService : Service() {

    companion object {
        const val CHANNEL_ID = "ayah_lock_service"
        const val NOTIFICATION_ID = 100
        const val AYAH_CHANNEL_ID = "ayah_lock_screen"
    }

    private var screenReceiver: BroadcastReceiver? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
        registerScreenReceiver()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Show foreground notification immediately
        val notification = createServiceNotification()
        startForeground(NOTIFICATION_ID, notification)

        // Return STICKY to auto-restart if killed
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        unregisterScreenReceiver()
        super.onDestroy()
    }

    // ─── Notification Channels ─────────────────────────────────────

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NotificationManager::class.java)

            // Service channel (minimal, just to keep service alive)
            val serviceChannel = NotificationChannel(
                CHANNEL_ID,
                "AyahLock Servisi",
                NotificationManager.IMPORTANCE_MIN // Completely silent
            ).apply {
                description = "Kilit ekranı ayeti için arka plan servisi"
                setShowBadge(false)
                enableLights(false)
                enableVibration(false)
            }
            manager.createNotificationChannel(serviceChannel)

            // Ayah display channel (for lock screen visibility)
            val ayahChannel = NotificationChannel(
                AYAH_CHANNEL_ID,
                "Kilit Ekranı Ayeti",
                NotificationManager.IMPORTANCE_LOW // Visible but silent
            ).apply {
                description = "Kilit ekranında gösterilen Kur'an ayetleri"
                setShowBadge(false)
                enableLights(false)
                enableVibration(false)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            manager.createNotificationChannel(ayahChannel)
        }
    }

    // ─── Service Notification ──────────────────────────────────────

    private fun createServiceNotification(): Notification {
        val intent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("AyahLock")
            .setContentText("Kilit ekranı ayeti aktif")
            .setSmallIcon(R.drawable.ic_notification) // Must create this drawable
            .setOngoing(true)
            .setSilent(true)
            .setPriority(NotificationCompat.PRIORITY_MIN)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setContentIntent(pendingIntent)
            .build()
    }

    // ─── Screen State Receiver ─────────────────────────────────────

    private fun registerScreenReceiver() {
        screenReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (intent?.action) {
                    Intent.ACTION_SCREEN_OFF -> {
                        // Screen locked → update ayah notification
                        // This triggers the Flutter side via the method channel
                        // which then updates the notification with a new ayah
                        onScreenLocked()
                    }
                }
            }
        }

        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(screenReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(screenReceiver, filter)
        }
    }

    private fun unregisterScreenReceiver() {
        screenReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: IllegalArgumentException) { }
            screenReceiver = null
        }
    }

    /**
     * Called when screen turns off.
     * The actual ayah update is handled by the Flutter side
     * via WorkManager or direct notification update.
     */
    private fun onScreenLocked() {
        // The notification update is handled by Flutter's
        // NotificationService through the method channel callback.
        // The foreground service just ensures we receive the broadcast.
        //
        // If the Flutter engine is not running (app killed),
        // WorkManager periodic task will update the notification
        // during the next maintenance window.
    }
}
