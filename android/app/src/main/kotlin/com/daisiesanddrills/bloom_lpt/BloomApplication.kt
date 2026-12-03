package com.daisiesanddrills.bloom_lpt

import android.app.Application
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build

/**
 * Lightweight Application subclass that dynamically listens for
 * [Intent.ACTION_SCREEN_ON] and [Intent.ACTION_USER_PRESENT] so the
 * Bloom LPT Motivation Widget randomizes a fresh study quote every time
 * the user turns on their screen.
 */
class BloomApplication : Application() {

    private val screenWakeReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == Intent.ACTION_SCREEN_ON ||
                intent.action == Intent.ACTION_USER_PRESENT
            ) {
                BloomMotivationWidgetProvider.randomizeAllWidgets(context)
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(screenWakeReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(screenWakeReceiver, filter)
        }
    }
}
