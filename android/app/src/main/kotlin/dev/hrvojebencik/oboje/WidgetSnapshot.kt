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

/**
 * The privacy-minimal snapshot the app writes through home_widget
 * (`WidgetSnapshot` in lib/features/widgets/domain/widget_snapshot.dart):
 * ready-to-show, already localized text. [read] returns the "not paired"
 * placeholder when nothing has been written yet or after sign-out.
 */
class WidgetSnapshot(private val json: JSONObject?) {
    val paired: Boolean get() = json?.optBoolean("paired", false) ?: false

    /**
     * This month's "€… spent together in …" line. `null` for a 1.0
     * snapshot (it wrote `balance` instead) until the app rewrites it: the
     * widget then shows only the next date, never a stale "owes you".
     */
    val spendText: String? get() = json?.optJSONObject("spend")?.optString("text")?.ifEmpty { null }

    /**
     * The next-date sentence as it reads on [today] (`yyyy-MM-dd`): the
     * app writes one per day up to the event (`next.days`), so the text
     * rolls over at midnight without the app. `null` once the event's day
     * has passed. Snapshots without `days` fall back to `next.text`.
     */
    fun nextText(today: String): String? {
        val next = json?.optJSONObject("next") ?: return null
        val days = next.optJSONArray("days")
            ?: return next.optString("text").ifEmpty { null }
        var last: String? = null
        for (i in 0 until days.length()) {
            val entry = days.optJSONObject(i) ?: continue
            val day = entry.optString("day")
            if (day == today) return entry.optString("text").ifEmpty { null }
            last = day
        }
        // Before the first entry (clock moved back): the written text.
        // After the last one: the event is over.
        return if (last != null && today > last) null else next.optString("text").ifEmpty { null }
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
    val nothingPlanned: String get() = string("nothingPlanned", "Nothing planned yet")
    val listDone: String get() = string("listDone", "Nothing left to get")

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
