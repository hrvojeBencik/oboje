package dev.hrvojebencik.oboje

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * "This month and next date": what the couple spent together this month
 * and the next shared date. Tap opens the app. (Class and view ids keep
 * their 1.0 "balance" names so widgets already placed keep working.)
 */
class BalanceWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = WidgetSnapshot.read(widgetData)
        val next = snapshot.nextText(WidgetSnapshot.today())
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_balance)
            if (!snapshot.paired) {
                views.setTextViewText(R.id.balance_text, snapshot.notPaired)
                views.setViewVisibility(R.id.balance_divider, View.GONE)
                views.setViewVisibility(R.id.next_text, View.GONE)
            } else {
                val spend = snapshot.spendText
                val nextLine = next ?: snapshot.nothingPlanned
                if (spend == null) {
                    // A 1.0 snapshot: just the next date, in the lead slot.
                    views.setTextViewText(R.id.balance_text, nextLine)
                    views.setViewVisibility(R.id.balance_divider, View.GONE)
                    views.setViewVisibility(R.id.next_text, View.GONE)
                } else {
                    views.setTextViewText(R.id.balance_text, spend)
                    views.setTextViewText(R.id.next_text, nextLine)
                    views.setViewVisibility(R.id.balance_divider, View.VISIBLE)
                    views.setViewVisibility(R.id.next_text, View.VISIBLE)
                }
            }
            views.setOnClickPendingIntent(android.R.id.background, WidgetSnapshot.openApp(context, 1))
            appWidgetManager.updateAppWidget(id, views)
        }
        WidgetSnapshot.scheduleMidnightRefresh(context, BalanceWidgetProvider::class.java)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        WidgetSnapshot.scheduleMidnightRefresh(context, BalanceWidgetProvider::class.java)
    }
}
