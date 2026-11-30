package dev.hrvojebencik.oboje

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/** One upcoming event as the snapshot writes it, with its countdown for [today]. */
class UpcomingEvent(json: JSONObject, today: String) {
    val id: String = json.optString("id")
    val title: String = json.optString("title")
    val location: String? = if (json.isNull("location")) null else json.optString("location").ifEmpty { null }

    /** "Mon, 23 Nov · 18:30" (or "· All day"). */
    val dateLine: String = "${json.optString("date")} · ${json.optString("time")}"

    /** "Today", "Tomorrow", "In 3 days" as it reads on [today]. */
    val countdown: String = run {
        val days = json.optJSONArray("days")
        var match: String? = null
        if (days != null) {
            for (i in 0 until days.length()) {
                val entry = days.optJSONObject(i) ?: continue
                if (entry.optString("day") == today) match = entry.optString("when")
            }
        }
        match ?: json.optString("when")
    }
}

/**
 * The privacy-minimal snapshot the app writes through home_widget
 * (`WidgetSnapshot` in lib/features/widgets/domain/widget_snapshot.dart):
 * ready-to-show, already localized text. [read] returns the "not paired"
 * placeholder when nothing has been written yet or after sign-out.
 */
class WidgetSnapshot(private val json: JSONObject?) {
    val paired: Boolean get() = json?.optBoolean("paired", false) ?: false

    /**
     * The first event whose day has not passed on [today] (`yyyy-MM-dd`):
     * the app writes a few upcoming ones, so the widget moves on to the
     * next by itself after midnight. `null` when there is none.
     */
    fun upcoming(today: String): UpcomingEvent? {
        val array = json?.optJSONArray("events") ?: return null
        for (i in 0 until array.length()) {
            val event = array.optJSONObject(i) ?: continue
            if (event.optString("day") >= today) return UpcomingEvent(event, today)
        }
        return null
    }

    val listId: String? get() = json?.optJSONObject("list")?.optString("id")?.ifEmpty { null }
    val listName: String? get() = json?.optJSONObject("list")?.optString("name")?.ifEmpty { null }
    val listMore: String?
        get() = json?.optJSONObject("list")?.let { if (it.isNull("more")) null else it.optString("more") }

    val items: List<String>
        get() {
            val array = json?.optJSONObject("list")?.optJSONArray("items") ?: return emptyList()
            return (0 until array.length()).map { array.getString(it) }
        }

    private fun string(key: String, fallback: String): String =
        json?.optJSONObject("strings")?.optString(key)?.ifEmpty { null } ?: fallback

    val notPaired: String get() = string("notPaired", "Not paired yet")
    val noLists: String get() = string("noLists", "No lists yet")
    val listDone: String get() = string("listDone", "Nothing left to get")
    val noUpcoming: String get() = string("noUpcoming", "No upcoming dates")
    val noUpcomingHint: String get() = string("noUpcomingHint", "Add a date to see it here.")
    val addExpense: String get() = string("addExpense", "Add expense")

    companion object {
        private const val KEY = "oboje_widget_snapshot"

        fun read(prefs: SharedPreferences): WidgetSnapshot {
            val raw = prefs.getString(KEY, null) ?: return WidgetSnapshot(null)
            return try {
                WidgetSnapshot(JSONObject(raw))
            } catch (e: Exception) {
                WidgetSnapshot(null)
            }
        }

        /** Today's date as the snapshot's `next.days[].day` spells it. */
        fun today(): String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)

        /**
         * Asks for one redraw of [provider]'s widgets shortly after the next
         * midnight, so the countdown moves to the new day. Inexact, so it
         * needs no permission and is batched with other wake-ups; re-armed
         * on every update.
         */
        fun scheduleMidnightRefresh(context: Context, provider: Class<*>) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            val intent = Intent(context, provider).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            }
            val pending = PendingIntent.getBroadcast(
                context,
                provider.name.hashCode(),
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            if (ids.isEmpty()) {
                alarms.cancel(pending)
                return
            }
            val next = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            alarms.set(AlarmManager.RTC, next.timeInMillis, pending)
        }

        /** Opens the app on [uri] (a deep link), or just launches it when null. */
        fun openApp(context: Context, requestCode: Int, uri: Uri? = null): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                if (uri != null) {
                    action = Intent.ACTION_VIEW
                    data = uri
                } else {
                    action = Intent.ACTION_MAIN
                    addCategory(Intent.CATEGORY_LAUNCHER)
                }
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}
