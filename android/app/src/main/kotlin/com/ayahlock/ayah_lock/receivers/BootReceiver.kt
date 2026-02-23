package com.ayahlock.ayah_lock.receivers

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import com.ayahlock.ayah_lock.services.LockScreenService

/**
 * Boot receiver to restart the foreground service after device reboot.
 *
 * Registered in AndroidManifest.xml with:
 * - RECEIVE_BOOT_COMPLETED permission
 * - LOCKED_BOOT_COMPLETED for direct boot mode
 *
 * When the device reboots, this receiver starts the LockScreenService
 * so the ayah lock screen notification resumes automatically.
 */
class BootReceiver : BroadcastReceiver() {
    
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_LOCKED_BOOT_COMPLETED
        ) {
            // Check if user had the lock screen feature enabled
            val prefs = context.getSharedPreferences(
                "ayahlock_prefs",
                Context.MODE_PRIVATE
            )
            val isEnabled = prefs.getBoolean("lock_notification_enabled", false)
            
            if (isEnabled) {
                val serviceIntent = Intent(context, LockScreenService::class.java)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(serviceIntent)
                } else {
                    context.startService(serviceIntent)
                }
            }
        }
    }
}
