package dev.niman.niman

/**
 * The name an app that takes selected text is listed under.
 *
 * Android names an activity by its own label, falls back to its app's, and
 * with neither answers the class's name; some apps write the class's name as
 * the label themselves. A reader should never see one: the app's label takes
 * its place.
 */
object ProcessTextLabel {
    /** Three names or more joined by dots, as a class is written in full. */
    private val qualified = Regex("""^\.?[A-Za-z_$][\w$]*(\.[A-Za-z_$][\w$]*){2,}$""")

    /** One name ending as an activity's class does: `ShareActivity`. */
    private val activity = Regex("""^\.?[\w$]*Activity$""")

    /**
     * What the activity [className] of an app called [appLabel] is called:
     * its own [label], unless it has none or it is a class's name. Empty when
     * neither says anything a reader could use.
     */
    fun choose(label: String?, className: String, appLabel: String?): String {
        val own = label?.trim().orEmpty()
        if (own.isNotEmpty() && !isClassName(own, className)) return own
        val app = appLabel?.trim().orEmpty()
        return if (isClassName(app, className)) "" else app
    }

    /** Whether [label] is code, not a name: [className], or one like it. */
    fun isClassName(label: String, className: String): Boolean {
        if (label.any(Char::isWhitespace)) return false
        if (label == className || qualified.matches(label) || activity.matches(label)) {
            return true
        }
        // The class's own short name, where it reads as code: `ProcessText`,
        // but not `Translate`, which is a name as good as any.
        val short = className.substringAfterLast('.')
        return label.trimStart('.') == short && short.drop(1).any { it.isUpperCase() || it == '_' }
    }
}
