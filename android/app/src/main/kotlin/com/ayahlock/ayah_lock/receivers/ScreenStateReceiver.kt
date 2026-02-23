package com.ayahlock.ayah_lock.receivers

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * BroadcastReceiver for screen state changes.
 *
 * Listens for:
 * - ACTION_SCREEN_OFF: Screen turned off (phone locked)
 * - ACTION_SCREEN_ON: Screen turned on
 * - ACTION_USER_PRESENT: User unlocked the device
 *
 * IMPORTANT NOTES:
 * 1. This receiver MUST be registered dynamically (not in manifest).
 *    ACTION_SCREEN_OFF/ON are protected intents since Android 3.1.
 * 2. The receiver runs on the main thread — keep callbacks light.
 * 3. This receiver is active only while the app process is alive.
 *    The LockScreenService (foreground service) keeps the process alive.
 *
 * @param onEvent Callback function that receives event name:
 *   - "onScreenOff" when screen turns off
 *   - "onScreenOn" when screen turns on
 *   - "onUserPresent" when device is unlocked
 */
class ScreenStateReceiver(
    private val onEvent: (String) -> Unit
) : BroadcastReceiver() {

    override fun onReceive(context: Context?, intent: Intent?) {
        when (intent?.action) {
            Intent.ACTION_SCREEN_OFF -> {
                // Screen turned off → phone is being locked
                // This is our primary trigger to update the ayah
                onEvent("onScreenOff")
            }
            Intent.ACTION_SCREEN_ON -> {
                // Screen turned on (before unlock)
                // Could be used for analytics or pre-rendering
                onEvent("onScreenOn")
            }
            Intent.ACTION_USER_PRESENT -> {
                // User has unlocked the device
                // Could be used to prepare next ayah in advance
                onEvent("onUserPresent")
            }
        }
    }
}
