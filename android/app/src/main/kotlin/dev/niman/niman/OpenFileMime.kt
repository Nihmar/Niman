package dev.niman.niman

/**
 * The type a file is offered to other apps as (#1109).
 *
 * An app picks itself out of the system's list by the type of what it is
 * handed, so a PDF or a book has to say what it is. The types a library
 * holds are named here; anything else is offered as `*` and left to the
 * system to match by the file's name.
 */
object OpenFileMime {
    /** Offered for a file whose extension is not known here. */
    const val ANY = "*/*"

    private val byExtension = mapOf(
        "pdf" to "application/pdf",
        "epub" to "application/epub+zip",
        "cbz" to "application/vnd.comicbook+zip",
        "cbr" to "application/vnd.comicbook-rar",
        "cb7" to "application/x-cb7",
        "cbt" to "application/x-cbt",
        "md" to "text/markdown",
        "markdown" to "text/markdown",
        "txt" to "text/plain",
        "png" to "image/png",
        "jpg" to "image/jpeg",
        "jpeg" to "image/jpeg",
        "gif" to "image/gif",
        "webp" to "image/webp",
        "bmp" to "image/bmp",
        "mp3" to "audio/mpeg",
        "m4a" to "audio/mp4",
        "wav" to "audio/x-wav",
        "ogg" to "audio/ogg",
        "flac" to "audio/flac",
        "mp4" to "video/mp4",
        "zip" to "application/zip",
    )

    /** The comic extension each comic type stands for (#1420), old names too. */
    private val comicByMime = mapOf(
        "application/vnd.comicbook+zip" to "cbz",
        "application/x-cbz" to "cbz",
        "application/vnd.comicbook-rar" to "cbr",
        "application/x-cbr" to "cbr",
        "application/x-cb7" to "cb7",
        "application/x-cbt" to "cbt",
    )

    /**
     * What a file handed over as [mime] is called: [name], with the
     * extension its comic type stands for added when it does not end in
     * one (#1420). Dart tells a comic by its name, and a provider may name
     * it without the extension; any other type leaves [name] alone.
     */
    fun nameFor(name: String, mime: String?): String {
        val type = mime?.lowercase() ?: return name
        val extension = comicByMime[type] ?: return name
        if (comicByMime.containsValue(name.substringAfterLast('.', "").lowercase())) {
            return name
        }
        return "$name.$extension"
    }

    /** The type for a file called [name], by its extension, any case. */
    fun forName(name: String): String {
        val dot = name.lastIndexOf('.')
        if (dot <= 0 || dot == name.length - 1) return ANY
        return byExtension[name.substring(dot + 1).lowercase()] ?: ANY
    }
}
