package dev.hrvojebencik.oboje

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * The next shared date: countdown, title, day and time, location. The
 * snapshot carries a few upcoming events with a countdown per coming day,
 * so the widget moves on at midnight (re-armed by an inexact alarm) without
 * the app. Tapping opens the event via `oboje://calendar?event=<id>`, or
 * the calendar when there is none.
 */
class NextDateWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = WidgetSnapshot.read(widgetData)
        val event = if (snapshot.paired) snapshot.upcoming(WidgetSnapshot.today()) else null
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_next_date)
            val showEvent = event != null
            val showEmpty = snapshot.paired && event == null
            views.setViewVisibility(R.id.event_content, if (showEvent) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.empty_content, if (showEmpty) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.empty_text, if (snapshot.paired) View.GONE else View.VISIBLE)
            if (event != null) {
                views.setTextViewText(R.id.countdown, event.countdown)
                views.setTextViewText(R.id.title, event.title)
                views.setTextViewText(R.id.date_line, event.dateLine)
                // Room for the location line: the title shrinks to one line.
                views.setInt(R.id.title, "setMaxLines", if (event.location == null) 2 else 1)
                views.setViewVisibility(
                    R.id.location_row,
                    if (event.location == null) View.GONE else View.VISIBLE,
                )
                event.location?.let { views.setTextViewText(R.id.location, it) }
            } else if (showEmpty) {
                views.setTextViewText(R.id.empty_title, snapshot.noUpcoming)
                views.setTextViewText(R.id.empty_hint, snapshot.noUpcomingHint)
            } else {
                views.setTextViewText(R.id.empty_text, snapshot.notPaired)
            }
            val base = Uri.parse("oboje://calendar")
            val uri = event?.let { base.buildUpon().appendQueryParameter("event", it.id).build() } ?: base
            views.setOnClickPendingIntent(
                android.R.id.background,
                WidgetSnapshot.openApp(context, 3, if (snapshot.paired) uri else null),
            )
            appWidgetManager.updateAppWidget(id, views)
        }
        WidgetSnapshot.scheduleMidnightRefresh(context, NextDateWidgetProvider::class.java)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        WidgetSnapshot.scheduleMidnightRefresh(context, NextDateWidgetProvider::class.java)
    }
}
