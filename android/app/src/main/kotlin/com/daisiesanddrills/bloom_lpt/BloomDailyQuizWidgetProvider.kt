package com.daisiesanddrills.bloom_lpt

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Handler
import android.os.Looper
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray

class BloomDailyQuizWidgetProvider : AppWidgetProvider() {

    companion object {
        const val PREFS_NAME = "bloom_home_widget_prefs"
        const val ACTION_ANSWER = "com.daisiesanddrills.bloom_lpt.ACTION_WIDGET_ANSWER"
        const val ACTION_NEXT = "com.daisiesanddrills.bloom_lpt.ACTION_WIDGET_NEXT"
        const val EXTRA_CHOICE_INDEX = "choice_index"
        private const val AUTO_NEXT_DELAY_MS = 5000L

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
        private const val KEY_ANSWER_TOKEN = "widget_answer_token"
        private const val KEY_FALLBACK_INDEX = "widget_fallback_index"

        private val mainHandler = Handler(Looper.getMainLooper())

        private val correctCheers = arrayOf(
            "Correct! You're blooming, Future LPT!",
            "Spot on! One step closer to that license!",
            "Nailed it! Keep that momentum shining!",
            "Awesome job! Your hard work is paying off!"
        )

        private val wrongCheers = arrayOf(
            "Keep going, you've got this!",
            "Every mistake builds mastery!",
            "Nice try — you'll nail it next time!",
            "Stay blooming, Future LPT!"
        )

        private data class FallbackItem(
            val id: String,
            val prompt: String,
            val choices: Array<String>,
            val correctIndex: Int
        )

        private val fallbackQuestions = arrayOf(
            FallbackItem(
                "w_fb_1",
                "Which Philippine law professionalized teaching and established the LET?",
                arrayOf("RA 7836", "RA 9155", "RA 10533", "RA 4670"),
                0
            ),
            FallbackItem(
                "w_fb_2",
                "Which law is known as the Magna Carta for Public School Teachers?",
                arrayOf("RA 7836", "RA 4670", "RA 9293", "RA 10533"),
                1
            ),
            FallbackItem(
                "w_fb_3",
                "Who proposed the Zone of Proximal Development (ZPD) in learning?",
                arrayOf("Jean Piaget", "B.F. Skinner", "Lev Vygotsky", "Erik Erikson"),
                2
            ),
            FallbackItem(
                "w_fb_4",
                "Which law established the Enhanced Basic Education (K to 12) program?",
                arrayOf("RA 9155", "RA 7722", "RA 4670", "RA 10533"),
                3
            ),
            FallbackItem(
                "w_fb_5",
                "Assessment FOR learning is primarily what type of assessment?",
                arrayOf("Formative", "Summative", "Placement", "Norm-referenced"),
                0
            )
        )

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

        private fun advanceToNextQuestion(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val poolJson = prefs.getString(KEY_POOL_JSON, null)
            val now = System.currentTimeMillis()

            if (!poolJson.isNullOrBlank()) {
                try {
                    val arr = JSONArray(poolJson)
                    if (arr.length() > 1) {
                        val nextIdx = (prefs.getInt(KEY_POOL_INDEX, 0) + 1) % arr.length()
                        val item = arr.getJSONObject(nextIdx)
                        val choices = item.getJSONArray("choices")
                        if (choices.length() >= 4) {
                            prefs.edit()
                                .putInt(KEY_POOL_INDEX, nextIdx)
                                .putLong(KEY_LAST_ROTATED_MS, now)
                                .putLong(KEY_ANSWER_TOKEN, now)
                                .putString(KEY_QUESTION_ID, item.getString("id"))
                                .putString(KEY_QUESTION_TEXT, item.getString("prompt"))
                                .putString(KEY_CHOICE_0, choices.getString(0))
                                .putString(KEY_CHOICE_1, choices.getString(1))
                                .putString(KEY_CHOICE_2, choices.getString(2))
                                .putString(KEY_CHOICE_3, choices.getString(3))
                                .putInt(KEY_CORRECT_INDEX, item.getInt("correctIndex"))
                                .putInt(KEY_SELECTED_INDEX, -1)
                                .apply()
                            updateAllWidgets(context)
                            return
                        }
                    }
                } catch (_: Exception) {
                    // Fall through to built-in PRC LET fallback pool
                }
            }

            // Built-in fallback rotation so the widget is always interactive even before first sync
            val nextFb = (prefs.getInt(KEY_FALLBACK_INDEX, 0) + 1) % fallbackQuestions.size
            val fb = fallbackQuestions[nextFb]
            prefs.edit()
                .putInt(KEY_FALLBACK_INDEX, nextFb)
                .putLong(KEY_LAST_ROTATED_MS, now)
                .putLong(KEY_ANSWER_TOKEN, now)
                .putString(KEY_QUESTION_ID, fb.id)
                .putString(KEY_QUESTION_TEXT, fb.prompt)
                .putString(KEY_CHOICE_0, fb.choices[0])
                .putString(KEY_CHOICE_1, fb.choices[1])
                .putString(KEY_CHOICE_2, fb.choices[2])
                .putString(KEY_CHOICE_3, fb.choices[3])
                .putInt(KEY_CORRECT_INDEX, fb.correctIndex)
                .putInt(KEY_SELECTED_INDEX, -1)
                .apply()
            updateAllWidgets(context)
        }

        private fun rotateQuestionIfDue(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val refreshHours = prefs.getInt(KEY_REFRESH_HOURS, 24).coerceAtLeast(1)
            val lastRotated = prefs.getLong(KEY_LAST_ROTATED_MS, 0L)
            val now = System.currentTimeMillis()
            val intervalMs = refreshHours * 3600_000L

            if (lastRotated > 0L && (now - lastRotated) < intervalMs) {
                return
            }
            advanceToNextQuestion(context)
        }

        private fun updateSingleWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val questionText = prefs.getString(
                KEY_QUESTION_TEXT,
                fallbackQuestions[0].prompt
            ) ?: fallbackQuestions[0].prompt
            val choices = arrayOf(
                prefs.getString(KEY_CHOICE_0, fallbackQuestions[0].choices[0]) ?: fallbackQuestions[0].choices[0],
                prefs.getString(KEY_CHOICE_1, fallbackQuestions[0].choices[1]) ?: fallbackQuestions[0].choices[1],
                prefs.getString(KEY_CHOICE_2, fallbackQuestions[0].choices[2]) ?: fallbackQuestions[0].choices[2],
                prefs.getString(KEY_CHOICE_3, fallbackQuestions[0].choices[3]) ?: fallbackQuestions[0].choices[3]
            )
            val correctIndex = prefs.getInt(KEY_CORRECT_INDEX, 0).coerceIn(0, 3)
            val selectedIndex = prefs.getInt(KEY_SELECTED_INDEX, -1)
            val darkMode = prefs.getBoolean(KEY_DARK_MODE, false)

            val views = RemoteViews(context.packageName, R.layout.bloom_daily_quiz_widget)

            val primaryInk = if (darkMode) Color.parseColor("#FFD873") else Color.parseColor("#3A1D0C")
            val bodyInk = if (darkMode) Color.parseColor("#F5F1EA") else Color.parseColor("#1B1C19")
            val mutedInk = if (darkMode) Color.parseColor("#C5BDB2") else Color.parseColor("#474744")
            val cardBg = if (darkMode) R.drawable.widget_card_bg_dark else R.drawable.widget_card_bg_light
            val defaultOptBg = if (darkMode) R.drawable.widget_opt_bg_dark else R.drawable.widget_opt_bg_light

            views.setInt(R.id.widget_root, "setBackgroundResource", cardBg)
            views.setTextColor(R.id.widget_title, primaryInk)
            views.setTextColor(R.id.widget_question, primaryInk)
            views.setTextViewText(R.id.widget_question, questionText)

            val optionIds = intArrayOf(
                R.id.widget_opt_0,
                R.id.widget_opt_1,
                R.id.widget_opt_2,
                R.id.widget_opt_3
            )
            val letters = arrayOf("A", "B", "C", "D")

            for (i in 0..3) {
                views.setTextViewText(optionIds[i], "${letters[i]}. ${choices[i]}")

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

            if (selectedIndex >= 0) {
                val isCorrect = selectedIndex == correctIndex
                val cheerIdx = (prefs.getLong(KEY_ANSWER_TOKEN, 0L) % 4L).toInt().coerceIn(0, 3)
                val feedbackText = if (isCorrect) {
                    "✓ ${correctCheers[cheerIdx]}"
                } else {
                    "Answer: ${letters[correctIndex]} • ${wrongCheers[cheerIdx]}"
                }
                val feedbackColor = if (isCorrect) {
                    if (darkMode) Color.parseColor("#A7F37A") else Color.parseColor("#2B5000")
                } else {
                    if (darkMode) Color.parseColor("#FFB4AB") else Color.parseColor("#BA1A1A")
                }
                views.setViewVisibility(R.id.widget_feedback, View.VISIBLE)
                views.setTextViewText(R.id.widget_feedback, feedbackText)
                views.setTextColor(R.id.widget_feedback, feedbackColor)

                views.setViewVisibility(R.id.widget_next_btn, View.VISIBLE)
                val nextIntent = Intent(context, BloomDailyQuizWidgetProvider::class.java).apply {
                    action = ACTION_NEXT
                }
                val nextPending = PendingIntent.getBroadcast(
                    context,
                    201,
                    nextIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_next_btn, nextPending)
            } else {
                views.setViewVisibility(R.id.widget_feedback, View.GONE)
                views.setViewVisibility(R.id.widget_next_btn, View.GONE)
            }

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPending = PendingIntent.getActivity(
                context,
                200,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_logo, openPending)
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
        when (intent.action) {
            ACTION_ANSWER -> {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                if (prefs.getInt(KEY_SELECTED_INDEX, -1) >= 0) {
                    return
                }
                val chosen = intent.getIntExtra(EXTRA_CHOICE_INDEX, -1)
                if (chosen in 0..3) {
                    val correct = prefs.getInt(KEY_CORRECT_INDEX, 0)
                    val qId = prefs.getString(KEY_QUESTION_ID, "") ?: ""
                    val isCorrect = chosen == correct
                    val answerToken = System.currentTimeMillis()
                    prefs.edit()
                        .putInt(KEY_SELECTED_INDEX, chosen)
                        .putLong(KEY_ANSWER_TOKEN, answerToken)
                        .putString(KEY_PENDING_Q_ID, qId)
                        .putBoolean(KEY_PENDING_CORRECT, isCorrect)
                        .apply()
                    updateAllWidgets(context)

                    // Auto-advance to the next question after 5 seconds unless user already tapped Next
                    val appContext = context.applicationContext
                    mainHandler.postDelayed({
                        val currentPrefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                        if (currentPrefs.getLong(KEY_ANSWER_TOKEN, 0L) == answerToken &&
                            currentPrefs.getInt(KEY_SELECTED_INDEX, -1) >= 0
                        ) {
                            advanceToNextQuestion(appContext)
                        }
                    }, AUTO_NEXT_DELAY_MS)
                }
            }
            ACTION_NEXT -> {
                advanceToNextQuestion(context.applicationContext)
            }
        }
    }
}
