package com.daisiesanddrills.bloom_lpt

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import java.util.Calendar

class BloomReminderReceiver : BroadcastReceiver() {

    companion object {
        // IMPORTANCE_HIGH enables heads-up pop-up banners outside the app.
        private const val CHANNEL_ID = "bloom_daily_reminder_high"
        private const val NOTIFICATION_ID = 7001
        private const val REQUEST_CODE = 7002

        private const val PREFS_NAME = "bloom_reminder_prefs"
        private const val KEY_ENABLED = "reminder_enabled"
        private const val KEY_HOUR = "reminder_hour"
        private const val KEY_MINUTE = "reminder_minute"
        private const val KEY_PERMISSION_REQUESTED = "notif_permission_requested"
        private const val ACTION_FIRE_REMINDER =
            "com.daisiesanddrills.bloom_lpt.ACTION_FIRE_DAILY_REMINDER"

        /**
         * Verifies both OS-level app notification enablement (API 24+) and the
         * Android 13+ POST_NOTIFICATIONS runtime permission.
         */
        fun hasNotificationPermission(context: Context): Boolean {
            val manager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            val appEnabled = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                manager?.areNotificationsEnabled() ?: false
            } else {
                true
            }
            if (!appEnabled) return false
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                return context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                    PackageManager.PERMISSION_GRANTED
            }
            return true
        }

        fun hasRequestedNotificationPermission(context: Context): Boolean {
            return context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .getBoolean(KEY_PERMISSION_REQUESTED, false)
        }

        fun markNotificationPermissionRequested(context: Context) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_PERMISSION_REQUESTED, true)
                .apply()
        }

        private fun buildReminderPendingIntent(context: Context): PendingIntent {
            val intent = Intent(context, BloomReminderReceiver::class.java).apply {
                action = ACTION_FIRE_REMINDER
            }
            return PendingIntent.getBroadcast(
                context,
                REQUEST_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        /**
         * Persists the user's daily reminder preference and schedules the Doze-safe
         * alarm ONLY when Android notification permission is currently granted.
         * Returns true if the alarm was scheduled, false if paused due to missing permission.
         */
        fun scheduleDaily(context: Context, hour: Int, minute: Int): Boolean {
            val safeHour = hour.coerceIn(0, 23)
            val safeMinute = minute.coerceIn(0, 59)

            // Persist schedule natively so BOOT_COMPLETED / TIME_SET can restore it.
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_ENABLED, true)
                .putInt(KEY_HOUR, safeHour)
                .putInt(KEY_MINUTE, safeMinute)
                .apply()

            if (!hasNotificationPermission(context)) {
                cancelPendingAlarmOnly(context)
                return false
            }

            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pending = buildReminderPendingIntent(context)

            val calendar = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, safeHour)
                set(Calendar.MINUTE, safeMinute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                // Always schedule in the future (at least 5 min ahead so an early
                // OEM alarm fire inside onReceive always rolls cleanly to tomorrow).
                if (timeInMillis <= System.currentTimeMillis() + 5 * 60_000L) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }

            // setAndAllowWhileIdle delivers reliably even in Doze mode without
            // requiring SCHEDULE_EXACT_ALARM restricted permission.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    calendar.timeInMillis,
                    pending
                )
            } else {
                alarmManager.set(
                    AlarmManager.RTC_WAKEUP,
                    calendar.timeInMillis,
                    pending
                )
            }
            return true
        }

        /**
         * Cancels any pending AlarmManager trigger without erasing the user's
         * saved preference (used when Android notification permission is revoked).
         */
        fun cancelPendingAlarmOnly(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmManager.cancel(buildReminderPendingIntent(context))
        }

        fun cancel(context: Context) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_ENABLED, false)
                .apply()

            cancelPendingAlarmOnly(context)
        }

        fun rescheduleIfEnabled(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            if (!prefs.getBoolean(KEY_ENABLED, false)) {
                cancelPendingAlarmOnly(context)
                return
            }
            if (!hasNotificationPermission(context)) {
                cancelPendingAlarmOnly(context)
                return
            }
            val hour = prefs.getInt(KEY_HOUR, 19)
            val minute = prefs.getInt(KEY_MINUTE, 0)
            scheduleDaily(context, hour, minute)
        }

        fun showHeadsUpNotification(
            context: Context,
            title: String = "Time for your daily LET review!",
            body: String = "Take a quick review session on Daisies&Drills to stay consistent with your preparation."
        ): Boolean {
            if (!hasNotificationPermission(context)) return false
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "Daily LPT Study Reminders",
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = "Gentle daily study reminders for your LET review."
                    enableVibration(true)
                    lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                }
                manager.createNotificationChannel(channel)
            }

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val contentPending = PendingIntent.getActivity(
                context,
                REQUEST_CODE + 1,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
                    .setPriority(Notification.PRIORITY_HIGH)
                    .setDefaults(Notification.DEFAULT_ALL)
            }

            val notification = builder
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(body)
                .setCategory(Notification.CATEGORY_REMINDER)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setAutoCancel(true)
                .setContentIntent(contentPending)
                .build()

            manager.notify(NOTIFICATION_ID, notification)
            return true
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> {
                rescheduleIfEnabled(context)
            }
            ACTION_FIRE_REMINDER -> {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val enabled = prefs.getBoolean(KEY_ENABLED, false)
                if (!enabled || !hasNotificationPermission(context)) {
                    cancelPendingAlarmOnly(context)
                    return
                }
                showHeadsUpNotification(context)
                // Chain tomorrow's Doze-safe reminder automatically
                rescheduleIfEnabled(context)
            }
        }
    }
}
