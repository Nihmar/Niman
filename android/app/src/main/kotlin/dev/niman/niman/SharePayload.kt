package dev.niman.niman

/**
 * The map a shared file goes to Dart as (#40).
 *
 * `opened` says the file came from "Open with" (`ACTION_VIEW`) rather than
 * the share sheet (`ACTION_SEND`): an opened book is read, a sent one is
 * converted into notes (#281). It is left out when the file was sent, so a
 * payload without it, from an older side, reads as sent.
 */
internal object SharePayload {
    /** The payload of the copy at [path], known by [name]. */
    fun file(path: String, name: String, opened: Boolean): Map<String, String> {
        val payload = mutableMapOf("type" to "file", "path" to path, "name" to name)
        if (opened) payload["opened"] = "true"
        return payload
    }
}
