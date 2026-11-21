package dev.hrvojebencik.oboje

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * The most recently used list with its first open items. Rows are plain:
 * ticking an item must go through the app's database and sync outbox,
 * which a widget cannot reach without the Flutter engine. Tapping opens
 * the list via `oboje://shopping?list=<id>`.
 */
class ShoppingWidgetProvider : HomeWidgetProvider() {
    private val rowIds = intArrayOf(
        R.id.row1, R.id.row2, R.id.row3, R.id.row4, R.id.row5,
    )
    private val rowTextIds = intArrayOf(
        R.id.row1_text, R.id.row2_text, R.id.row3_text, R.id.row4_text, R.id.row5_text,
    )

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val snapshot = WidgetSnapshot.read(widgetData)
        val listId = snapshot.listId
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_shopping)
            val hasList = snapshot.paired && listId != null
            views.setViewVisibility(R.id.list_content, if (hasList) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.empty_text, if (hasList) View.GONE else View.VISIBLE)
            if (!hasList) {
                views.setTextViewText(
                    R.id.empty_text,
                    if (snapshot.paired) snapshot.noLists else snapshot.notPaired,
                )
            } else {
                views.setTextViewText(R.id.list_name, snapshot.listName ?: "")
                val items = snapshot.items
                rowIds.forEachIndexed { index, rowId ->
                    val text = items.getOrNull(index)
                    views.setViewVisibility(rowId, if (text == null) View.GONE else View.VISIBLE)
                    if (text != null) views.setTextViewText(rowTextIds[index], text)
                }
                val note = when {
                    items.isEmpty() -> snapshot.listDone
                    else -> snapshot.listMore
                }
                views.setViewVisibility(R.id.more_text, if (note == null) View.GONE else View.VISIBLE)
                if (note != null) views.setTextViewText(R.id.more_text, note)
            }
            val uri = listId?.let {
                Uri.parse("oboje://shopping").buildUpon().appendQueryParameter("list", it).build()
            }
            views.setOnClickPendingIntent(
                android.R.id.background,
                WidgetSnapshot.openApp(context, 2, if (snapshot.paired) uri else null),
            )
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
