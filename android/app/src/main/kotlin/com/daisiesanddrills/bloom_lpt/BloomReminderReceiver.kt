package com.daisiesanddrills.bloom_lpt

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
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
        private const val ACTION_FIRE_REMINDER =
            "com.daisiesanddrills.bloom_lpt.ACTION_FIRE_DAILY_REMINDER"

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

        fun scheduleDaily(context: Context, hour: Int, minute: Int) {
            val safeHour = hour.coerceIn(0, 23)
            val safeMinute = minute.coerceIn(0, 59)

            // Persist schedule natively so BOOT_COMPLETED / TIME_SET can restore it.
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_ENABLED, true)
                .putInt(KEY_HOUR, safeHour)
                .putInt(KEY_MINUTE, safeMinute)
                .apply()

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
        }

        fun cancel(context: Context) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_ENABLED, false)
                .apply()

            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmManager.cancel(buildReminderPendingIntent(context))
        }

        fun rescheduleIfEnabled(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            if (!prefs.getBoolean(KEY_ENABLED, false)) return
            val hour = prefs.getInt(KEY_HOUR, 19)
            val minute = prefs.getInt(KEY_MINUTE, 0)
            scheduleDaily(context, hour, minute)
        }

        fun showHeadsUpNotification(
            context: Context,
            title: String = "Time for your LPT mini drill!",
            body: String = "Take a quick 5-minute review on Daisies&Drills to keep your streak blooming."
        ) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    "Daily LPT Study Reminders",
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = "Pop-up reminders to keep your LPT study streak blooming."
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
                showHeadsUpNotification(context)
                // Chain tomorrow's Doze-safe reminder automatically
                rescheduleIfEnabled(context)
            }
        }
    }
}
