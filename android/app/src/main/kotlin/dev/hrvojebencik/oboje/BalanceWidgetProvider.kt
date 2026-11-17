package dev.hrvojebencik.oboje

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** Balance sentence and the next shared date. Tap opens the app. */
class BalanceWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = WidgetSnapshot.read(widgetData)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_balance)
            if (!snapshot.paired) {
                views.setTextViewText(R.id.balance_text, snapshot.notPaired)
                views.setViewVisibility(R.id.balance_divider, View.GONE)
                views.setViewVisibility(R.id.next_text, View.GONE)
            } else {
                views.setTextViewText(R.id.balance_text, snapshot.balanceText ?: "")
                views.setTextViewText(R.id.next_text, snapshot.nextText ?: snapshot.nothingPlanned)
                views.setViewVisibility(R.id.balance_divider, View.VISIBLE)
                views.setViewVisibility(R.id.next_text, View.VISIBLE)
            }
            views.setOnClickPendingIntent(R.id.widget_root, WidgetSnapshot.openApp(context, 1))
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
