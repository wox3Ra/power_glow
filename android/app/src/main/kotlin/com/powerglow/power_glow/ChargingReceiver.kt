package com.powerglow.power_glow

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import android.provider.Settings

class ChargingReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == "android.intent.action.LOCKED_BOOT_COMPLETED") return

        if (intent.action != Intent.ACTION_POWER_CONNECTED) return

        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val autoLaunch = prefs.getBoolean("flutter.autoLaunch", true)
        if (!autoLaunch) return

        val pm = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val screenWasOn = pm.isInteractive

        @Suppress("DEPRECATION")
        val wl = pm.newWakeLock(
            PowerManager.SCREEN_BRIGHT_WAKE_LOCK or PowerManager.ACQUIRE_CAUSES_WAKEUP,
            "PowerGlow:ChargingLaunch"
        )
        wl.acquire(10000L)

        prefs.edit()
            .putBoolean("flutter.pendingChargingAutoLaunch", true)
            .putBoolean("flutter.chargingScreenWasOn", screenWasOn)
            .apply()

        val serviceClass = if (Settings.canDrawOverlays(context))
            ChargingOverlayService::class.java  // Direct launch via 1px overlay window — no popup
        else
            ChargingLaunchService::class.java   // Fallback: fullscreen-intent notification

        val serviceIntent = Intent(context, serviceClass)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }
    }
}
