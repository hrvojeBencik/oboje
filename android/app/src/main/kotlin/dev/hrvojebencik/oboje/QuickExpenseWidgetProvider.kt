package dev.hrvojebencik.oboje

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * One compact (1x1 by default) tap target that opens the add-expense sheet via
 * `oboje://expense`. Not paired (or locked): the calm line from the
 * snapshot instead, and a tap just opens the app.
 */
class QuickExpenseWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = WidgetSnapshot.read(widgetData)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_quick_expense)
            views.setViewVisibility(R.id.add_content, if (snapshot.paired) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.empty_text, if (snapshot.paired) View.GONE else View.VISIBLE)
            if (snapshot.paired) {
                views.setTextViewText(R.id.add_label, snapshot.addExpense)
            } else {
                views.setTextViewText(R.id.empty_text, snapshot.notPaired)
            }
            views.setOnClickPendingIntent(
                android.R.id.background,
                WidgetSnapshot.openApp(context, 4, if (snapshot.paired) Uri.parse("oboje://expense") else null),
            )
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
