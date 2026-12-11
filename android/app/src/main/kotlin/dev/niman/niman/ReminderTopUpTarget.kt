package dev.niman.niman

import org.json.JSONObject
import java.net.URLEncoder

/**
 * What the reminders' background top-up hands the Dart callback (#1490):
 * the `niman://reminders-topup` URI Dart parses (`parseReminderTopUpUri`),
 * built from the state the foreground leaves in the widget storage under
 * [KEY] — `{"library": path, "language": id}`.
 *
 * A state with no library names nothing to top up (the foreground records
 * none when no reminder is wanted), and gets no target. Plain JVM code, so
 * the URI is tested without a device.
 */
object ReminderTopUpTarget {
    /** The URI host the Dart callback routes to the top-up. */
    const val HOST = "reminders-topup"

    /** The key of the state in the widget storage. */
    const val KEY = "reminders_topup"

    /** The refresh URI of the recorded [state], or null when it names no library. */
    fun uriString(state: String?): String? {
        val parsed = state?.let { runCatching { JSONObject(it) }.getOrNull() } ?: return null
        val library = string(parsed, "library")
        if (library.isEmpty()) return null
        val params = mutableListOf("library" to library)
        val language = string(parsed, "language")
        if (language.isNotEmpty()) params += "lg" to language
        return "niman://$HOST?" + params.joinToString("&") { (key, value) ->
            "$key=${URLEncoder.encode(value, "UTF-8")}"
        }
    }

    /** The [key] string of [item]; an absent key or a JSON null reads as empty. */
    private fun string(item: JSONObject, key: String): String {
        val value = item.opt(key)
        return if (value == null || value == JSONObject.NULL) "" else value.toString()
    }
}
