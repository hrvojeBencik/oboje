package dev.hrvojebencik.oboje

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * The next calendar date: countdown, title, day, time and (when resized wider
 * than compact 2x2) location. The snapshot carries upcoming events with a
 * countdown per coming day, so the widget moves on at midnight (re-armed by an
 * inexact alarm) without the app. Tapping opens the event via
 * `oboje://calendar?event=<id>`, or the calendar when there is none.
 */
class NextDateWidgetProvider : HomeWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        if (WidgetSnapshot.isClockChange(intent)) {
            WidgetSnapshot.requestUpdate(context, NextDateWidgetProvider::class.java)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = WidgetSnapshot.read(widgetData)
        val today = WidgetSnapshot.today()
        val tomorrow = WidgetSnapshot.tomorrow()
        val event = if (snapshot.paired) snapshot.upcoming(today, tomorrow) else null
        for (id in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(id)
            val minWidthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 110)
            val minHeightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110)
            val compact = minWidthDp < 200 && minHeightDp < 180

            val views = RemoteViews(context.packageName, R.layout.widget_next_date)
            val showEvent = event != null
            val showEmpty = snapshot.paired && event == null
            views.setViewVisibility(R.id.event_content, if (showEvent) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.empty_content, if (showEmpty) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.empty_text, if (snapshot.paired) View.GONE else View.VISIBLE)
            if (event != null) {
                views.setTextViewText(R.id.countdown, event.countdown)
                views.setTextViewText(R.id.title, event.title)
                val showLocation = !compact && event.location != null
                views.setInt(R.id.title, "setMaxLines", if (showLocation) 1 else 2)
                // The "just me" lock sits in the time row, so a personal event
                // keeps that row at every size.
                if (compact || event.personal) {
                    views.setTextViewText(R.id.date_line, event.date)
                    views.setViewVisibility(R.id.time_row, View.VISIBLE)
                    views.setTextViewText(R.id.time_line, event.time)
                    views.setViewVisibility(
                        R.id.personal_icon,
                        if (event.personal) View.VISIBLE else View.GONE,
                    )
                } else {
                    views.setTextViewText(R.id.date_line, event.dateLine)
                    views.setViewVisibility(R.id.time_row, View.GONE)
                }
                views.setViewVisibility(
                    R.id.location_row,
                    if (showLocation) View.VISIBLE else View.GONE,
                )
                if (showLocation) views.setTextViewText(R.id.location, event.location)
            } else if (showEmpty) {
                views.setTextViewText(R.id.empty_title, snapshot.noUpcoming)
                views.setTextViewText(R.id.empty_hint, snapshot.noUpcomingHint)
            } else {
                views.setTextViewText(R.id.empty_text, snapshot.notPaired)
            }
            val uri = event?.let { WidgetSnapshot.eventUri(it.id) } ?: Uri.parse("oboje://calendar")
            views.setOnClickPendingIntent(
                android.R.id.background,
                WidgetSnapshot.openApp(context, 3, if (snapshot.paired) uri else null),
            )
            appWidgetManager.updateAppWidget(id, views)
        }
        WidgetSnapshot.scheduleMidnightRefresh(context, NextDateWidgetProvider::class.java)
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
        WidgetSnapshot.scheduleMidnightRefresh(context, NextDateWidgetProvider::class.java)
    }
}
