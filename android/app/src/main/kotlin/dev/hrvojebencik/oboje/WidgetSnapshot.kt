package dev.hrvojebencik.oboje

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import org.json.JSONObject

/**
 * The privacy-minimal snapshot the app writes through home_widget
 * (`WidgetSnapshot` in lib/features/widgets/domain/widget_snapshot.dart):
 * ready-to-show, already localized text. [read] returns the "not paired"
 * placeholder when nothing has been written yet or after sign-out.
 */
class WidgetSnapshot(private val json: JSONObject?) {
    val paired: Boolean get() = json?.optBoolean("paired", false) ?: false

    val balanceText: String? get() = json?.optJSONObject("balance")?.optString("text")?.ifEmpty { null }

    val nextText: String? get() = json?.optJSONObject("next")?.optString("text")?.ifEmpty { null }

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
