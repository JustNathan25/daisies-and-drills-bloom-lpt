package com.daisiesanddrills.bloom_lpt

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Color
import android.widget.RemoteViews
import kotlin.random.Random

/**
 * Native Android Lock Screen & Home Screen Motivational Widget for
 * Daisies&Drills: Bloom LPT.
 *
 * - Styled in the app's Sunflower Yellow + Warm Paper-White / Espresso palette.
 * - Displays the app name only (no logo) + a randomized LPT study quote.
 * - Randomizes without immediate repeat on every screen wake, unlock,
 *   periodic OS refresh, or manual shuffle tap.
 */
class BloomMotivationWidgetProvider : AppWidgetProvider() {

    companion object {
        const val PREFS_NAME = "bloom_motivation_widget_prefs"
        const val KEY_LAST_QUOTE_INDEX = "last_quote_index"
        const val ACTION_NEXT_QUOTE = "com.daisiesanddrills.bloom_lpt.ACTION_NEXT_MOTIVATION_QUOTE"

        /**
         * 50 concise, warm, LPT/LET-focused motivational quotes
         * (12–22 words each: quick to read at a glance on the lock screen).
         */
        val QUOTES: List<String> = listOf(
            "One short drill today puts you one step closer to seeing your name on the PRC LPT passers list.",
            "Future Teacher, even ten focused minutes of review right now builds real confidence for board exam day.",
            "Every question you miss in practice is one less mistake you will make in the actual LET.",
            "Your future students are waiting for the licensed teacher you are working so hard to become.",
            "Small daily drills beat last-minute cramming every single time. Open Bloom LPT and keep your streak alive.",
            "You did not come this far just to stop now—claim that LPT license one review session at a time.",
            "Consistency turns ordinary study days into extraordinary PRC board exam results. Start one quick drill.",
            "A tired mind still grows when you show up for five honest practice items. You can do this, Guro.",
            "Master one concept today, and tomorrow's mock exam will already feel lighter and more familiar.",
            "The best teachers never stop learning—treat today's review as your first gift to your future classroom.",
            "Do not wait for a perfect three-hour block; ten minutes of smart spaced repetition works wonders.",
            "Read the rationale, understand the principle, and watch your board readiness bloom day by day.",
            "Discipline is choosing five practice questions over five minutes of endless scrolling. Future LPT, let's go!",
            "Every ProfEd principle and GenEd drill you finish today is an investment in your teaching oath.",
            "Progress feels quiet while you study, until the day you finally see 'PASSED' beside your name.",
            "You are capable, prepared, and growing sharper with every review. Trust your daily routine.",
            "One page of your reviewer today is better than a hundred pages planned for someday.",
            "Board exams reward steady habits, not panic. Breathe deep and answer a few items right now.",
            "Turn your phone unlock into a study cue—five minutes of Bloom LPT keeps your memory fresh.",
            "Future Licensed Professional Teacher, your patience and grit today will inspire a classroom tomorrow.",
            "Struggling with a tough topic means your brain is building stronger connections. Keep going!",
            "Success on the LET is built in quiet mornings, short breaks, and honest self-check drills.",
            "Your dream of wearing that teacher's badge starts with the choice you make right now.",
            "Review what you missed yesterday—spaced repetition turns weak topics into your strongest scores.",
            "No effort is ever wasted; every drill sharpens your judgment for situational classroom questions.",
            "Stay gentle with yourself, stay faithful to your schedule, and let your scores climb naturally.",
            "When motivation feels low, let your dream of teaching carry you through one quick 5-item drill.",
            "Every great Filipino teacher once stood where you are now—reviewing one question at a time.",
            "You do not have to master everything today; you only have to move forward from yesterday.",
            "Confidence on exam day comes from recognizing patterns you already practiced here. Keep drilling!",
            "Make today count, Future LPT—your future self will thank you for showing up right now.",
            "A few focused questions before you rest helps lock today's lessons into long-term memory.",
            "Let your love for teaching outshine your exam anxiety. Take one calm step forward today.",
            "Slow progress is still real progress. Keep showing up and let your readiness bloom.",
            "Your hard work in private will become the license you proudly carry into your classroom.",
            "Challenge yourself with one timed drill today—practice under calm pressure builds board-day poise.",
            "Remember why you chose education: to shape lives. Let that purpose fuel today's review.",
            "Each completed module is proof that you finish what you start. Keep building momentum!",
            "Even on busy days, a quick 5-minute drill protects your streak and keeps recall sharp.",
            "You are closer to your LPT license today than you were last week. Do not lose your rhythm.",
            "Mistakes during review are stepping stones, not verdicts. Learn the why and move ahead stronger.",
            "Feed your focus, silence the doubt, and answer a few PRC-style questions right now.",
            "Passing the LET is not luck—it is the quiet result of showing up every single day.",
            "Take a deep breath, open your reviewer, and give your dream ten honest minutes today.",
            "Every concept you understand deeply today is one more point secured on examination day.",
            "Future Guro, your dedication today is writing the story your students will one day admire.",
            "Great scores grow from small, faithful study sessions. Plant another seed with one quick drill.",
            "Stay curious, stay steady, and keep trusting the daily drills that sharpen your mind.",
            "Today is another chance to turn yesterday's hard questions into tomorrow's easy wins.",
            "One day soon, you will sign your name with 'LPT' at the end. Keep studying toward that moment!"
        )

        fun pickNextQuoteIndex(context: Context): Int {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val lastIndex = prefs.getInt(KEY_LAST_QUOTE_INDEX, -1)
            val total = QUOTES.size
            if (total <= 1) return 0
            var next = Random.nextInt(total)
            if (next == lastIndex) {
                next = (next + 1 + Random.nextInt(total - 1)) % total
            }
            prefs.edit().putInt(KEY_LAST_QUOTE_INDEX, next).apply()
            return next
        }

        fun randomizeAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, BloomMotivationWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            if (ids.isEmpty()) return
            val quoteIndex = pickNextQuoteIndex(context)
            for (id in ids) {
                updateSingleWidget(context, manager, id, quoteIndex)
            }
        }

        fun syncThemeOnAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, BloomMotivationWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            if (ids.isEmpty()) return
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val currentIndex = prefs.getInt(KEY_LAST_QUOTE_INDEX, 0).coerceIn(0, QUOTES.lastIndex)
            for (id in ids) {
                updateSingleWidget(context, manager, id, currentIndex)
            }
        }

        private fun isDarkModeEnabled(context: Context): Boolean {
            val widgetPrefs = context.getSharedPreferences(
                BloomDailyQuizWidgetProvider.PREFS_NAME,
                Context.MODE_PRIVATE
            )
            if (widgetPrefs.contains(BloomDailyQuizWidgetProvider.KEY_DARK_MODE)) {
                return widgetPrefs.getBoolean(BloomDailyQuizWidgetProvider.KEY_DARK_MODE, false)
            }
            val nightMask = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
            return nightMask == Configuration.UI_MODE_NIGHT_YES
        }

        private fun updateSingleWidget(
            context: Context,
            manager: AppWidgetManager,
            appWidgetId: Int,
            quoteIndex: Int
        ) {
            val views = RemoteViews(context.packageName, R.layout.bloom_motivation_widget)
            val darkMode = isDarkModeEnabled(context)
            val quote = QUOTES[quoteIndex.coerceIn(0, QUOTES.lastIndex)]

            views.setInt(
                R.id.motivation_widget_root,
                "setBackgroundResource",
                if (darkMode) R.drawable.widget_card_bg_dark else R.drawable.widget_card_bg_light
            )
            views.setTextColor(
                R.id.motivation_brand_title,
                Color.parseColor(if (darkMode) "#FFC815" else "#3A1D0C")
            )
            views.setTextColor(
                R.id.motivation_quote_text,
                Color.parseColor(if (darkMode) "#F8F1E5" else "#231C14")
            )
            views.setTextColor(
                R.id.motivation_footer_text,
                Color.parseColor(if (darkMode) "#B9ACA0" else "#7D7267")
            )
            views.setTextColor(
                R.id.motivation_next_btn,
                Color.parseColor(if (darkMode) "#FFC815" else "#8A6E57")
            )
            views.setTextViewText(R.id.motivation_quote_text, quote)

            // Tapping the card opens Daisies&Drills: Bloom LPT
            val launchIntent = context.packageManager
                .getLaunchIntentForPackage(context.packageName)
                ?.apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
            if (launchIntent != null) {
                val openPending = PendingIntent.getActivity(
                    context,
                    7200 + appWidgetId,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.motivation_widget_root, openPending)
            }

            // Tapping the subtle ↻ icon immediately randomizes another quote
            val nextIntent = Intent(context, BloomMotivationWidgetProvider::class.java).apply {
                action = ACTION_NEXT_QUOTE
            }
            val nextPending = PendingIntent.getBroadcast(
                context,
                7300 + appWidgetId,
                nextIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.motivation_next_btn, nextPending)

            manager.updateAppWidget(appWidgetId, views)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val quoteIndex = pickNextQuoteIndex(context)
        for (id in appWidgetIds) {
            updateSingleWidget(context, appWidgetManager, id, quoteIndex)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_NEXT_QUOTE,
            Intent.ACTION_USER_PRESENT,
            Intent.ACTION_SCREEN_ON -> {
                randomizeAllWidgets(context)
            }
        }
    }
}
