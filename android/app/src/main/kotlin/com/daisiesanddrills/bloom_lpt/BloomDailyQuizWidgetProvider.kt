package com.daisiesanddrills.bloom_lpt

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews
import org.json.JSONArray

class BloomDailyQuizWidgetProvider : AppWidgetProvider() {

    companion object {
        const val PREFS_NAME = "bloom_home_widget_prefs"
        const val ACTION_ANSWER = "com.daisiesanddrills.bloom_lpt.ACTION_WIDGET_ANSWER"
        const val EXTRA_CHOICE_INDEX = "choice_index"

        const val KEY_QUESTION_ID = "question_id"
        const val KEY_QUESTION_TEXT = "question_text"
        const val KEY_CHOICE_0 = "choice_0"
        const val KEY_CHOICE_1 = "choice_1"
        const val KEY_CHOICE_2 = "choice_2"
        const val KEY_CHOICE_3 = "choice_3"
        const val KEY_CORRECT_INDEX = "correct_index"
        const val KEY_SELECTED_INDEX = "selected_index"
        const val KEY_STREAK_DAYS = "streak_days"
        const val KEY_SHOW_STREAK = "show_streak"
        const val KEY_DARK_MODE = "dark_mode"
        const val KEY_REFRESH_HOURS = "refresh_hours"
        const val KEY_LAST_ROTATED_MS = "last_rotated_ms"
        const val KEY_POOL_JSON = "question_pool_json"
        const val KEY_POOL_INDEX = "question_pool_index"
        const val KEY_PENDING_Q_ID = "pending_answered_question_id"
        const val KEY_PENDING_CORRECT = "pending_answered_correct"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, BloomDailyQuizWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            if (ids.isNotEmpty()) {
                for (id in ids) {
                    updateSingleWidget(context, manager, id)
                }
            }
        }

        private fun rotateQuestionIfDue(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val poolJson = prefs.getString(KEY_POOL_JSON, null) ?: return
            val refreshHours = prefs.getInt(KEY_REFRESH_HOURS, 24).coerceAtLeast(1)
            val lastRotated = prefs.getLong(KEY_LAST_ROTATED_MS, 0L)
            val now = System.currentTimeMillis()
            val elapsedMs = now - lastRotated
            val intervalMs = refreshHours * 3600_000L

            if (lastRotated > 0L && elapsedMs < intervalMs) {
                return
            }

            try {
                val arr = JSONArray(poolJson)
                if (arr.length() <= 1) return
                val nextIdx = (prefs.getInt(KEY_POOL_INDEX, 0) + 1) % arr.length()
                val item = arr.getJSONObject(nextIdx)
                val choices = item.getJSONArray("choices")
                if (choices.length() < 4) return

                prefs.edit()
                    .putInt(KEY_POOL_INDEX, nextIdx)
                    .putLong(KEY_LAST_ROTATED_MS, now)
                    .putString(KEY_QUESTION_ID, item.getString("id"))
                    .putString(KEY_QUESTION_TEXT, item.getString("prompt"))
                    .putString(KEY_CHOICE_0, choices.getString(0))
                    .putString(KEY_CHOICE_1, choices.getString(1))
                    .putString(KEY_CHOICE_2, choices.getString(2))
                    .putString(KEY_CHOICE_3, choices.getString(3))
                    .putInt(KEY_CORRECT_INDEX, item.getInt("correctIndex"))
                    .putInt(KEY_SELECTED_INDEX, -1)
                    .apply()
            } catch (_: Exception) {
                // Ignore malformed cached pool
            }
        }

        private fun updateSingleWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val questionText = prefs.getString(
                KEY_QUESTION_TEXT,
                "Which Philippine law professionalized teaching and established the LET?"
            ) ?: "Which Philippine law professionalized teaching and established the LET?"
            val choices = arrayOf(
                prefs.getString(KEY_CHOICE_0, "RA 7836") ?: "RA 7836",
                prefs.getString(KEY_CHOICE_1, "RA 9155") ?: "RA 9155",
                prefs.getString(KEY_CHOICE_2, "RA 10533") ?: "RA 10533",
                prefs.getString(KEY_CHOICE_3, "RA 4670") ?: "RA 4670"
            )
            val correctIndex = prefs.getInt(KEY_CORRECT_INDEX, 0).coerceIn(0, 3)
            val selectedIndex = prefs.getInt(KEY_SELECTED_INDEX, -1)
            val streakDays = prefs.getInt(KEY_STREAK_DAYS, 0)
            val showStreak = prefs.getBoolean(KEY_SHOW_STREAK, true)
            val darkMode = prefs.getBoolean(KEY_DARK_MODE, false)

            val views = RemoteViews(context.packageName, R.layout.bloom_daily_quiz_widget)

            val primaryInk = if (darkMode) Color.parseColor("#FFD873") else Color.parseColor("#3A1D0C")
            val bodyInk = if (darkMode) Color.parseColor("#F5F1EA") else Color.parseColor("#1B1C19")
            val mutedInk = if (darkMode) Color.parseColor("#C5BDB2") else Color.parseColor("#474744")
            val dividerColor = if (darkMode) Color.parseColor("#3D352D") else Color.parseColor("#E4E2DD")
            val cardBg = if (darkMode) R.drawable.widget_card_bg_dark else R.drawable.widget_card_bg_light
            val defaultOptBg = if (darkMode) R.drawable.widget_opt_bg_dark else R.drawable.widget_opt_bg_light

            views.setInt(R.id.widget_root, "setBackgroundResource", cardBg)
            views.setTextColor(R.id.widget_title, primaryInk)
            views.setTextColor(R.id.widget_question, primaryInk)
            views.setTextViewText(R.id.widget_question, questionText)
            views.setInt(R.id.widget_divider, "setBackgroundColor", dividerColor)
            views.setTextColor(R.id.widget_open_app, primaryInk)

            val optionIds = intArrayOf(
                R.id.widget_opt_0,
                R.id.widget_opt_1,
                R.id.widget_opt_2,
                R.id.widget_opt_3
            )
            val letters = arrayOf("A.", "B.", "C.", "D.")

            for (i in 0..3) {
                views.setTextViewText(optionIds[i], "${letters[i]} ${choices[i]}")

                val bgRes: Int
                val textColor: Int
                if (selectedIndex >= 0) {
                    when {
                        i == correctIndex -> {
                            bgRes = R.drawable.widget_opt_bg_correct
                            textColor = Color.parseColor("#0E2000")
                        }
                        i == selectedIndex -> {
                            bgRes = R.drawable.widget_opt_bg_wrong
                            textColor = Color.parseColor("#410002")
                        }
                        else -> {
                            bgRes = defaultOptBg
                            textColor = mutedInk
                        }
                    }
                } else {
                    bgRes = defaultOptBg
                    textColor = bodyInk
                }

                views.setInt(optionIds[i], "setBackgroundResource", bgRes)
                views.setTextColor(optionIds[i], textColor)

                val answerIntent = Intent(context, BloomDailyQuizWidgetProvider::class.java).apply {
                    action = ACTION_ANSWER
                    putExtra(EXTRA_CHOICE_INDEX, i)
                }
                val pending = PendingIntent.getBroadcast(
                    context,
                    100 + i,
                    answerIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(optionIds[i], pending)
            }

            val statusText = when {
                selectedIndex == correctIndex -> "Correct! Daily drill complete."
                selectedIndex >= 0 -> "Good try! Review in app."
                showStreak -> "$streakDays-day streak • Tap to answer"
                else -> "Tap an option to answer"
            }
            val statusColor = when {
                selectedIndex == correctIndex -> Color.parseColor("#2B5000")
                selectedIndex >= 0 -> Color.parseColor("#BA1A1A")
                else -> mutedInk
            }
            views.setTextViewText(R.id.widget_status, statusText)
            views.setTextColor(R.id.widget_status, if (darkMode && selectedIndex < 0) mutedInk else statusColor)

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPending = PendingIntent.getActivity(
                context,
                200,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_open_app, openPending)
            views.setOnClickPendingIntent(R.id.widget_title, openPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        rotateQuestionIfDue(context)
        for (appWidgetId in appWidgetIds) {
            updateSingleWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_ANSWER) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            if (prefs.getInt(KEY_SELECTED_INDEX, -1) >= 0) {
                return
            }
            val chosen = intent.getIntExtra(EXTRA_CHOICE_INDEX, -1)
            if (chosen in 0..3) {
                val correct = prefs.getInt(KEY_CORRECT_INDEX, 0)
                val qId = prefs.getString(KEY_QUESTION_ID, "") ?: ""
                val isCorrect = chosen == correct
                prefs.edit()
                    .putInt(KEY_SELECTED_INDEX, chosen)
                    .putString(KEY_PENDING_Q_ID, qId)
                    .putBoolean(KEY_PENDING_CORRECT, isCorrect)
                    .apply()
                updateAllWidgets(context)
            }
        }
    }
}
