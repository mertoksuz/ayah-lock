package com.ayahlock.ayah_lock

import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.ayahlock.ayah_lock.receivers.ScreenStateReceiver
import com.ayahlock.ayah_lock.services.LockScreenService

/**
 * Main Activity for AyahLock Android app.
 *
 * Responsibilities:
 * 1. Register platform channel for Flutter <-> Native communication
 * 2. Manage ScreenStateReceiver lifecycle
 * 3. Start/stop the lock screen foreground service
 *
 * Architecture:
 * ┌─────────────────┐    MethodChannel    ┌──────────────────┐
 * │  Flutter         │ ◄──────────────── │  MainActivity     │
 * │  (Dart side)     │                    │  (Kotlin side)    │
 * └─────────────────┘                    └────────┬──────────┘
 *                                                  │
 *                                    ┌─────────────┴──────────────┐
 *                                    │                            │
 *                              ┌─────▼──────┐           ┌────────▼────────┐
 *                              │ ScreenState │           │ LockScreen      │
 *                              │ Receiver    │           │ Service         │
 *                              │ (broadcast) │           │ (foreground)    │
 *                              └─────────────┘           └─────────────────┘
 */
class MainActivity : FlutterActivity() {

    companion object {
        const val LOCK_SCREEN_CHANNEL = "com.ayahlock/lock_screen"
    }

    private var screenStateReceiver: ScreenStateReceiver? = null
    private var methodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Set up MethodChannel
        methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            LOCK_SCREEN_CHANNEL
        )

        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "startScreenStateListener" -> {
                    startScreenStateListener()
                    result.success(true)
                }
                "stopScreenStateListener" -> {
                    stopScreenStateListener()
                    result.success(true)
                }
                "startLockScreenService" -> {
                    startLockScreenForegroundService()
                    result.success(true)
                }
                "stopLockScreenService" -> {
                    stopLockScreenForegroundService()
                    result.success(true)
                }
                "isScreenStateListenerActive" -> {
                    result.success(screenStateReceiver != null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Register BroadcastReceiver for screen on/off events.
     *
     * IMPORTANT: ACTION_SCREEN_OFF and ACTION_SCREEN_ON cannot be
     * registered in AndroidManifest.xml — they MUST be registered
     * dynamically at runtime.
     */
    private fun startScreenStateListener() {
        if (screenStateReceiver != null) return

        screenStateReceiver = ScreenStateReceiver { event ->
            // Notify Flutter side about screen events
            runOnUiThread {
                methodChannel?.invokeMethod(event, null)
            }
        }

        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT) // After unlock
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(screenStateReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(screenStateReceiver, filter)
        }
    }

    /**
     * Unregister the screen state BroadcastReceiver.
     */
    private fun stopScreenStateListener() {
        screenStateReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: IllegalArgumentException) {
                // Receiver not registered
            }
            screenStateReceiver = null
        }
    }

    /**
     * Start the foreground service for persistent lock screen notifications.
     *
     * The foreground service:
     * - Keeps the app alive for BroadcastReceiver events
     * - Shows a persistent low-priority notification
     * - Is required on Android 8+ for background services
     */
    private fun startLockScreenForegroundService() {
        val serviceIntent = Intent(this, LockScreenService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(serviceIntent)
        } else {
            startService(serviceIntent)
        }
    }

    /**
     * Stop the foreground service.
     */
    private fun stopLockScreenForegroundService() {
        val serviceIntent = Intent(this, LockScreenService::class.java)
        stopService(serviceIntent)
    }

    override fun onDestroy() {
        stopScreenStateListener()
        super.onDestroy()
    }
}
