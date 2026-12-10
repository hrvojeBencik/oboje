package dev.hrvojebencik.oboje

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Upcoming calendar events grouped by day. Resizable from 4x2 up to 4x4,
 * dynamically showing as many grouped rows as cleanly fit the widget height.
 *
 * - Header tap opens `oboje://calendar`.
 * - Row tap opens `oboje://calendar?event=<id>`.
 * - Empty state tap opens `oboje://event`.
 * - Re-arms a midnight refresh alarm so past events drop off and day headers
 *   ("Today" / "Tomorrow") shift without the app running.
 */
class UpcomingWidgetProvider : HomeWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        if (WidgetSnapshot.isClockChange(intent)) {
            WidgetSnapshot.requestUpdate(context, UpcomingWidgetProvider::class.java)
            return
        }
        super.onReceive(context, intent)
    }

    private data class SlotIds(
        val container: Int,
        val day: Int,
        val row: Int,
        val time: Int,
        val title: Int,
        val location: Int,
        val personal: Int,
    )

    private val slots = listOf(
        SlotIds(R.id.slot1, R.id.slot1_day, R.id.slot1_row, R.id.slot1_time, R.id.slot1_title, R.id.slot1_location, R.id.slot1_personal),
        SlotIds(R.id.slot2, R.id.slot2_day, R.id.slot2_row, R.id.slot2_time, R.id.slot2_title, R.id.slot2_location, R.id.slot2_personal),
        SlotIds(R.id.slot3, R.id.slot3_day, R.id.slot3_row, R.id.slot3_time, R.id.slot3_title, R.id.slot3_location, R.id.slot3_personal),
        SlotIds(R.id.slot4, R.id.slot4_day, R.id.slot4_row, R.id.slot4_time, R.id.slot4_title, R.id.slot4_location, R.id.slot4_personal),
        SlotIds(R.id.slot5, R.id.slot5_day, R.id.slot5_row, R.id.slot5_time, R.id.slot5_title, R.id.slot5_location, R.id.slot5_personal),
        SlotIds(R.id.slot6, R.id.slot6_day, R.id.slot6_row, R.id.slot6_time, R.id.slot6_title, R.id.slot6_location, R.id.slot6_personal),
        SlotIds(R.id.slot7, R.id.slot7_day, R.id.slot7_row, R.id.slot7_time, R.id.slot7_title, R.id.slot7_location, R.id.slot7_personal),
        SlotIds(R.id.slot8, R.id.slot8_day, R.id.slot8_row, R.id.slot8_time, R.id.slot8_title, R.id.slot8_location, R.id.slot8_personal),
    )

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = WidgetSnapshot.read(widgetData)
        val today = WidgetSnapshot.today()
        val tomorrow = WidgetSnapshot.tomorrow()
        val events = if (snapshot.paired) snapshot.upcomingEvents(today, slots.size, tomorrow) else emptyList()

        val accentColor = colorCompat(context, R.color.widget_accent)
        val mutedColor = colorCompat(context, R.color.widget_text_muted)
        val calendarUri = Uri.parse("oboje://calendar")
        val addEventUri = Uri.parse("oboje://event")

        for (widgetId in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(widgetId)
            val minHeightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 120)
            val tall = minHeightDp >= 220

            val views = RemoteViews(context.packageName, R.layout.widget_upcoming)
            val showLocked = !snapshot.paired
            val showEmpty = snapshot.paired && events.isEmpty()
            val showList = snapshot.paired && events.isNotEmpty()

            views.setViewVisibility(R.id.empty_text, if (showLocked) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.locked_mark, if (showLocked) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.empty_content, if (showEmpty) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.list_content, if (showList) View.VISIBLE else View.GONE)

            if (showLocked) {
                views.setTextViewText(R.id.empty_text, snapshot.notPaired)
                views.setOnClickPendingIntent(
                    android.R.id.background,
                    WidgetSnapshot.openApp(context, 100 + widgetId, null),
                )
            } else if (showEmpty) {
                views.setTextViewText(R.id.empty_header, snapshot.upcomingTitle)
                views.setTextViewText(R.id.empty_title, snapshot.nothingPlanned)
                views.setTextViewText(R.id.empty_hint, "+ ${snapshot.addDateHint}")
                views.setOnClickPendingIntent(
                    android.R.id.background,
                    WidgetSnapshot.openApp(context, 200 + widgetId, addEventUri),
                )
            } else {
                views.setTextViewText(R.id.header_title, snapshot.upcomingTitle)
                val calendarIntent = WidgetSnapshot.openApp(context, 300 + widgetId, calendarUri)
                views.setOnClickPendingIntent(android.R.id.background, calendarIntent)
                views.setOnClickPendingIntent(R.id.upcoming_header, calendarIntent)

                // Budget vertical space so we never clip a half-visible row.
                // 32dp vertical padding + 22dp header = 54dp overhead.
                var remainingDp = (minHeightDp - 54).coerceAtLeast(48)
                var lastDay: String? = null
                var rendered = 0
                var overflow = false

                for (i in slots.indices) {
                    val slot = slots[i]
                    val event = events.getOrNull(i)
                    if (event == null || overflow) {
                        views.setViewVisibility(slot.container, View.GONE)
                        continue
                    }

                    val eventDay = event.displayDay(today)
                    val startsNewDay = eventDay != lastDay
                    val dayHeaderCost = if (startsNewDay) 19 else 0
                    val showLocation = tall && !event.location.isNullOrEmpty()
                    val rowCost = if (showLocation) 34 else 22

                    // Always render at least 1 event; stop in order once the next wouldn't fit.
                    if (rendered > 0 && (dayHeaderCost + rowCost) > remainingDp) {
                        overflow = true
                        views.setViewVisibility(slot.container, View.GONE)
                        continue
                    }

                    remainingDp -= (dayHeaderCost + rowCost)
                    rendered++
                    lastDay = eventDay

                    views.setViewVisibility(slot.container, View.VISIBLE)
                    if (startsNewDay) {
                        views.setViewVisibility(slot.day, View.VISIBLE)
                        views.setTextViewText(
                            slot.day,
                            event.dayLabel(today, tomorrow, snapshot.todayText, snapshot.tomorrowText),
                        )
                        views.setTextColor(slot.day, if (eventDay == today) accentColor else mutedColor)
                    } else {
                        views.setViewVisibility(slot.day, View.GONE)
                    }

                    views.setTextViewText(slot.time, event.time)
                    val titleText = if (!showLocation && !event.location.isNullOrEmpty()) {
                        "${event.title} · ${event.location}"
                    } else {
                        event.title
                    }
                    views.setTextViewText(slot.title, titleText)

                    if (showLocation) {
                        views.setViewVisibility(slot.location, View.VISIBLE)
                        views.setTextViewText(slot.location, event.location)
                    } else {
                        views.setViewVisibility(slot.location, View.GONE)
                    }

                    views.setViewVisibility(
                        slot.personal,
                        if (event.personal) View.VISIBLE else View.GONE,
                    )

                    views.setOnClickPendingIntent(
                        slot.row,
                        WidgetSnapshot.openApp(
                            context,
                            1000 + widgetId * 16 + i,
                            WidgetSnapshot.eventUri(event.id),
                        ),
                    )
                }
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
        WidgetSnapshot.scheduleMidnightRefresh(context, UpcomingWidgetProvider::class.java)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        onUpdate(context, appWidgetManager, intArrayOf(appWidgetId))
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        WidgetSnapshot.scheduleMidnightRefresh(context, UpcomingWidgetProvider::class.java)
    }

    @Suppress("DEPRECATION")
    private fun colorCompat(context: Context, resId: Int): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            context.getColor(resId)
        } else {
            context.resources.getColor(resId)
        }
}
