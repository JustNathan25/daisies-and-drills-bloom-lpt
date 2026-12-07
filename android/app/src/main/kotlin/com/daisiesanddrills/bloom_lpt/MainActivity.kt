package com.daisiesanddrills.bloom_lpt

import android.Manifest
import android.app.ActivityManager
import android.app.NotificationManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.daisiesanddrills.bloom_lpt/home_widget"
        private const val NOTIF_PERMISSION_REQ = 7101
    }

    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidget" -> {
                        val args = call.arguments as? Map<*, *>
                        if (args != null) {
                            val prefs = getSharedPreferences(
                                BloomDailyQuizWidgetProvider.PREFS_NAME,
                                Context.MODE_PRIVATE
                            )
                            val editor = prefs.edit()
                            val prevQuestionId = prefs.getString(
                                BloomDailyQuizWidgetProvider.KEY_QUESTION_ID,
                                null
                            )
                            val incomingQuestionId = args["questionId"] as? String
                            if (incomingQuestionId != null) {
                                editor.putString(
                                    BloomDailyQuizWidgetProvider.KEY_QUESTION_ID,
                                    incomingQuestionId
                                )
                                if (incomingQuestionId != prevQuestionId) {
                                    editor.putInt(
                                        BloomDailyQuizWidgetProvider.KEY_SELECTED_INDEX,
                                        -1
                                    )
                                }
                            }
                            (args["questionText"] as? String)?.let {
                                editor.putString(BloomDailyQuizWidgetProvider.KEY_QUESTION_TEXT, it)
                            }
                            val choices = args["choices"] as? List<*>
                            if (choices != null && choices.size >= 4) {
                                editor.putString(BloomDailyQuizWidgetProvider.KEY_CHOICE_0, choices[0]?.toString() ?: "")
                                editor.putString(BloomDailyQuizWidgetProvider.KEY_CHOICE_1, choices[1]?.toString() ?: "")
                                editor.putString(BloomDailyQuizWidgetProvider.KEY_CHOICE_2, choices[2]?.toString() ?: "")
                                editor.putString(BloomDailyQuizWidgetProvider.KEY_CHOICE_3, choices[3]?.toString() ?: "")
                            }
                            (args["correctIndex"] as? Number)?.let {
                                editor.putInt(BloomDailyQuizWidgetProvider.KEY_CORRECT_INDEX, it.toInt())
                            }
                            (args["refreshHours"] as? Number)?.let {
                                editor.putInt(BloomDailyQuizWidgetProvider.KEY_REFRESH_HOURS, it.toInt())
                            }
                            (args["questionPoolJson"] as? String)?.let {
                                editor.putString(BloomDailyQuizWidgetProvider.KEY_POOL_JSON, it)
                                editor.putInt(BloomDailyQuizWidgetProvider.KEY_POOL_INDEX, 0)
                                editor.putLong(BloomDailyQuizWidgetProvider.KEY_LAST_ROTATED_MS, System.currentTimeMillis())
                            }
                            if (args["resetAnswer"] == true) {
                                editor.putInt(BloomDailyQuizWidgetProvider.KEY_SELECTED_INDEX, -1)
                            }
                            (args["streakDays"] as? Number)?.let {
                                editor.putInt(BloomDailyQuizWidgetProvider.KEY_STREAK_DAYS, it.toInt())
                            }
                            (args["showStreak"] as? Boolean)?.let {
                                editor.putBoolean(BloomDailyQuizWidgetProvider.KEY_SHOW_STREAK, it)
                            }
                            (args["darkMode"] as? Boolean)?.let {
                                editor.putBoolean(BloomDailyQuizWidgetProvider.KEY_DARK_MODE, it)
                            }
                            editor.apply()
                            BloomDailyQuizWidgetProvider.updateAllWidgets(this)
                            BloomMotivationWidgetProvider.syncThemeOnAllWidgets(this)
                        }
                        result.success(true)
                    }

                    "requestPinWidget" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val manager = AppWidgetManager.getInstance(this)
                            val provider = ComponentName(
                                this,
                                BloomDailyQuizWidgetProvider::class.java
                            )
                            if (manager.isRequestPinAppWidgetSupported) {
                                val requested = manager.requestPinAppWidget(provider, null, null)
                                result.success(requested)
                            } else {
                                result.success(false)
                            }
                        } else {
                            result.success(false)
                        }
                    }

                    "requestPinMotivationWidget" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val manager = AppWidgetManager.getInstance(this)
                            val provider = ComponentName(
                                this,
                                BloomMotivationWidgetProvider::class.java
                            )
                            if (manager.isRequestPinAppWidgetSupported) {
                                val requested = manager.requestPinAppWidget(provider, null, null)
                                result.success(requested)
                            } else {
                                result.success(false)
                            }
                        } else {
                            result.success(false)
                        }
                    }

                    "consumePendingAnswer" -> {
                        val prefs = getSharedPreferences(
                            BloomDailyQuizWidgetProvider.PREFS_NAME,
                            Context.MODE_PRIVATE
                        )
                        val qId = prefs.getString(BloomDailyQuizWidgetProvider.KEY_PENDING_Q_ID, null)
                        if (qId != null && qId.isNotEmpty()) {
                            val isCorrect = prefs.getBoolean(
                                BloomDailyQuizWidgetProvider.KEY_PENDING_CORRECT,
                                false
                            )
                            prefs.edit()
                                .remove(BloomDailyQuizWidgetProvider.KEY_PENDING_Q_ID)
                                .remove(BloomDailyQuizWidgetProvider.KEY_PENDING_CORRECT)
                                .apply()
                            result.success(mapOf("questionId" to qId, "isCorrect" to isCorrect))
                        } else {
                            result.success(null)
                        }
                    }

                    "checkNotificationPermission" -> {
                        result.success(BloomReminderReceiver.hasNotificationPermission(this))
                    }

                    "getNotificationPermissionStatus" -> {
                        val manager =
                            getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                        val appNotifsEnabled = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            manager?.areNotificationsEnabled() ?: false
                        } else {
                            true
                        }
                        val status = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            val runtimeGranted =
                                checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                                    PackageManager.PERMISSION_GRANTED
                            when {
                                runtimeGranted && appNotifsEnabled -> "granted"
                                // Runtime permission granted, but user blocked notifications
                                // at the app level in Android Settings.
                                runtimeGranted && !appNotifsEnabled -> "permanentlyDenied"
                                else -> {
                                    val previouslyRequested =
                                        BloomReminderReceiver.hasRequestedNotificationPermission(this)
                                    val showRationale =
                                        shouldShowRequestPermissionRationale(
                                            Manifest.permission.POST_NOTIFICATIONS
                                        )
                                    when {
                                        !previouslyRequested && !showRationale -> "notDetermined"
                                        showRationale -> "denied"
                                        else -> "permanentlyDenied"
                                    }
                                }
                            }
                        } else {
                            // Android 12 and below do not use a runtime permission prompt.
                            if (appNotifsEnabled) "granted" else "permanentlyDenied"
                        }
                        result.success(status)
                    }

                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            val runtimeGranted =
                                checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                                    PackageManager.PERMISSION_GRANTED
                            if (runtimeGranted) {
                                // Respect app-level toggle without issuing a futile prompt.
                                result.success(BloomReminderReceiver.hasNotificationPermission(this))
                            } else {
                                BloomReminderReceiver.markNotificationPermissionRequested(this)
                                pendingPermissionResult?.success(false)
                                pendingPermissionResult = result
                                requestPermissions(
                                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                    NOTIF_PERMISSION_REQ
                                )
                            }
                        } else {
                            // Never invoke a runtime permission dialog on Android 12 and below.
                            result.success(BloomReminderReceiver.hasNotificationPermission(this))
                        }
                    }

                    "openNotificationSettings" -> {
                        try {
                            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                                }
                            } else {
                                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                    data = Uri.fromParts("package", packageName, null)
                                }
                            }
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            try {
                                val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                    data = Uri.fromParts("package", packageName, null)
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(fallback)
                                result.success(true)
                            } catch (_: Exception) {
                                result.success(false)
                            }
                        }
                    }

                    "scheduleDailyReminder" -> {
                        // Never trigger a runtime permission request during scheduling.
                        val args = call.arguments as? Map<*, *>
                        val enabled = args?.get("enabled") as? Boolean ?: false
                        val cancelOnly = args?.get("cancelOnly") as? Boolean ?: false
                        val hour = (args?.get("hour") as? Number)?.toInt() ?: 19
                        val minute = (args?.get("minute") as? Number)?.toInt() ?: 0

                        val scheduled = if (enabled) {
                            BloomReminderReceiver.scheduleDaily(this, hour, minute)
                        } else if (cancelOnly) {
                            BloomReminderReceiver.cancelPendingAlarmOnly(this)
                            true
                        } else {
                            BloomReminderReceiver.cancel(this)
                            true
                        }
                        result.success(scheduled)
                    }

                    "sendTestNotification" -> {
                        if (!BloomReminderReceiver.hasNotificationPermission(this)) {
                            result.success(false)
                        } else {
                            val sent = BloomReminderReceiver.showHeadsUpNotification(
                                this,
                                title = "Daisies&Drills: Bloom LPT",
                                body = "Daily study reminders are active! Tap to start your LET review."
                            )
                            result.success(sent)
                        }
                    }

                    "getDeviceSpecs" -> {
                        try {
                            val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                            val memInfo = ActivityManager.MemoryInfo()
                            am.getMemoryInfo(memInfo)
                            val totalRamMb = (memInfo.totalMem / (1024L * 1024L)).toInt()
                            val availRamMb = (memInfo.availMem / (1024L * 1024L)).toInt()
                            val cpuCores = Runtime.getRuntime().availableProcessors()
                            result.success(
                                mapOf(
                                    "totalRamMb" to totalRamMb,
                                    "availRamMb" to availRamMb,
                                    "isLowRamDevice" to am.isLowRamDevice,
                                    "cpuCores" to cpuCores,
                                    "sdkInt" to Build.VERSION.SDK_INT
                                )
                            )
                        } catch (_: Exception) {
                            result.success(null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIF_PERMISSION_REQ) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED &&
                BloomReminderReceiver.hasNotificationPermission(this)
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }
    }
}
