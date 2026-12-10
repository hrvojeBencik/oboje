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
import java.util.TimeZone
import kotlin.math.roundToInt

/** One upcoming event as the snapshot writes it, with its countdown for [today]. */
class UpcomingEvent(
    json: JSONObject,
    today: String,
    tomorrow: String = "",
    todayText: String? = null,
    tomorrowText: String? = null,
    locale: String? = null,
    inDaysOne: String? = null,
    inDaysFew: String? = null,
    inDaysOther: String? = null,
) {
    val id: String = json.optString("id")
    val title: String = json.optString("title")
    val location: String? = if (json.isNull("location")) null else json.optString("location").ifEmpty { null }
    val day: String = json.optString("day")
    val endDay: String? = if (json.isNull("endDay")) null else json.optString("endDay").ifEmpty { null }
    val effectiveEndDay: String get() = endDay ?: day
    val date: String = json.optString("date")
    val time: String = json.optString("time")
    val allDay: Boolean = json.optBoolean("allDay", false)
    val personal: Boolean = json.optBoolean("personal", false)

    /** "Mon, 23 Nov · 18:30" (or "· All day"). */
    val dateLine: String = "$date · $time"

    /** Ongoing multi-day events group under [today] instead of a past start day. */
    fun displayDay(today: String): String =
        if (day < today && effectiveEndDay >= today) today else day

    /** "Today", "Tomorrow", or the formatted calendar date ("Wed, 16 Dec"). */
    fun dayLabel(today: String, tomorrow: String, todayText: String, tomorrowText: String): String =
        when (displayDay(today)) {
            today -> todayText
            tomorrow -> tomorrowText
            else -> date
        }

    /** "Today", "Tomorrow", "In 3 days" as it reads on [today], computed natively. */
    val countdown: String = run {
        val delta = WidgetSnapshot.daysBetween(today, day)
        val native = when {
            delta != null && delta <= 0 && effectiveEndDay >= today -> todayText
            delta == 1 -> tomorrowText
            delta != null && delta >= 2 -> WidgetSnapshot.formatInDays(
                delta, locale, inDaysOne, inDaysFew, inDaysOther,
            )
            else -> null
        }
        if (native != null) {
            native
        } else {
            val days = json.optJSONArray("days")
            var match: String? = null
            if (days != null) {
                for (i in 0 until days.length()) {
                    val entry = days.optJSONObject(i) ?: continue
                    if (entry.optString("day") == today) match = entry.optString("when")
                }
            }
            match ?: when {
                todayText != null && day <= today && effectiveEndDay >= today -> todayText
                tomorrowText != null && tomorrow.isNotEmpty() && day == tomorrow -> tomorrowText
                else -> json.optString("when")
            }
        }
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
    fun upcoming(today: String, tomorrow: String = Companion.tomorrow()): UpcomingEvent? =
        upcomingEvents(today, limit = 1, tomorrow = tomorrow).firstOrNull()

    /**
     * Up to [limit] events whose day has not passed on [today] (`yyyy-MM-dd`),
     * in chronological order.
     */
    fun upcomingEvents(
        today: String,
        limit: Int,
        tomorrow: String = Companion.tomorrow(),
    ): List<UpcomingEvent> {
        val array = json?.optJSONArray("events") ?: return emptyList()
        val result = ArrayList<UpcomingEvent>(limit)
        for (i in 0 until array.length()) {
            if (result.size >= limit) break
            val event = array.optJSONObject(i) ?: continue
            val rawEndDay = if (event.isNull("endDay")) "" else event.optString("endDay")
            val effectiveEnd = rawEndDay.ifEmpty { event.optString("day") }
            if (effectiveEnd >= today) {
                result.add(
                    UpcomingEvent(
                        event,
                        today,
                        tomorrow,
                        todayText,
                        tomorrowText,
                        locale,
                        inDaysOne,
                        inDaysFew,
                        inDaysOther,
                    ),
                )
            }
        }
        return result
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

    private fun optionalString(key: String): String? =
        json?.optJSONObject("strings")?.let { if (it.isNull(key)) null else it.optString(key).ifEmpty { null } }

    val notPaired: String get() = string("notPaired", "Not paired yet")
    val noLists: String get() = string("noLists", "No lists yet")
    val listDone: String get() = string("listDone", "Nothing left to get")
    val noUpcoming: String get() = string("noUpcoming", "No upcoming dates")
    val noUpcomingHint: String get() = string("noUpcomingHint", "Add a date to see it here.")
    val addExpense: String get() = string("addExpense", "Add expense")
    val upcomingTitle: String get() = string("upcomingTitle", "Upcoming")
    val nothingPlanned: String get() = string("nothingPlanned", "Nothing planned")
    val addDateHint: String get() = string("addDateHint", "Add a date")
    val todayText: String get() = string("today", "Today")
    val tomorrowText: String get() = string("tomorrow", "Tomorrow")
    val justMe: String get() = string("justMe", "Just me")
    val locale: String? get() = optionalString("locale")
    val inDaysOne: String? get() = optionalString("inDaysOne")
    val inDaysFew: String? get() = optionalString("inDaysFew")
    val inDaysOther: String? get() = optionalString("inDaysOther")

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

        /** Today's date as the snapshot's `events[].day` spells it. */
        fun today(): String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)

        /** Tomorrow's date as the snapshot's `events[].day` spells it. */
        fun tomorrow(): String {
            val cal = Calendar.getInstance().apply { add(Calendar.DAY_OF_YEAR, 1) }
            return SimpleDateFormat("yyyy-MM-dd", Locale.US).format(cal.time)
        }

        /** DST-safe whole calendar days from [fromKey] to [toKey] (`yyyy-MM-dd`). */
        fun daysBetween(fromKey: String, toKey: String): Int? {
            val fromMs = parseUtcNoonMillis(fromKey) ?: return null
            val toMs = parseUtcNoonMillis(toKey) ?: return null
            return ((toMs - fromMs) / 86_400_000.0).roundToInt()
        }

        private fun parseUtcNoonMillis(key: String): Long? {
            val parts = key.split("-")
            if (parts.size != 3) return null
            val year = parts[0].toIntOrNull() ?: return null
            val month = parts[1].toIntOrNull() ?: return null
            val day = parts[2].toIntOrNull() ?: return null
            val cal = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
                clear()
                set(year, month - 1, day, 12, 0, 0)
                set(Calendar.MILLISECOND, 0)
            }
            return cal.timeInMillis
        }

        /** Formats "In N days" using the shipped localized plural templates. */
        fun formatInDays(
            count: Int,
            locale: String?,
            one: String?,
            few: String?,
            other: String?,
        ): String? {
            val lang = locale?.split('_', '-')?.firstOrNull()?.lowercase(Locale.US) ?: ""
            val template = if (lang in setOf("hr", "bs", "sr", "ru", "uk", "be")) {
                val mod10 = count % 10
                val mod100 = count % 100
                when {
                    mod10 == 1 && mod100 != 11 -> one ?: other
                    mod10 in 2..4 && mod100 !in 12..14 -> few ?: other
                    else -> other
                }
            } else {
                (if (count == 1) one else null) ?: other
            }
            return template?.replace("{n}", count.toString())
        }

        /** The user changed the phone's time zone, time or date. */
        fun isClockChange(intent: Intent): Boolean =
            intent.action == Intent.ACTION_TIMEZONE_CHANGED ||
                intent.action == Intent.ACTION_TIME_CHANGED

        /** Redraws [provider]'s widgets now, which also re-arms the midnight alarm. */
        fun requestUpdate(context: Context, provider: Class<*>) {
            val ids = AppWidgetManager.getInstance(context)
                .getAppWidgetIds(ComponentName(context, provider))
            if (ids.isEmpty()) return
            context.sendBroadcast(
                Intent(context, provider).apply {
                    action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                },
            )
        }

        /** Deep link opening an event in the calendar (`oboje://calendar?event=<id>`). */
        fun eventUri(eventId: String): Uri =
            Uri.parse("oboje://calendar").buildUpon().appendQueryParameter("event", eventId).build()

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
