package dev.niman.niman

import android.icu.text.BreakIterator
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/**
 * Where the words of a run of Chinese, Japanese, Thai, Lao, Khmer or
 * Myanmar text end (#1403).
 *
 * Android exposes ICU to apps only through Java: `wordBreaks` answers the
 * word boundaries of its text argument from `android.icu.text.BreakIterator`
 * (the root locale, whose dictionaries serve every one of those scripts) as
 * UTF-16 offsets, the same units Dart indexes by.
 */
class WordBreakBridge : MethodChannel.MethodCallHandler {

    companion object {
        /** The Dart-facing channel. */
        const val CHANNEL = "niman/wordbreak"
    }

    private var channel: MethodChannel? = null

    /** Wires the channel to the Flutter engine. */
    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).apply {
            setMethodCallHandler(this@WordBreakBridge)
        }
    }

    /** Drops the channel (the engine is going away). */
    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "wordBreaks" -> result.success(wordBreaks(call.arguments as? String ?: ""))
            else -> result.notImplemented()
        }
    }

    /** Every boundary of [text], from 0 to its length. */
    private fun wordBreaks(text: String): List<Int> {
        val iterator = BreakIterator.getWordInstance(Locale.ROOT)
        iterator.setText(text)
        val breaks = ArrayList<Int>()
        var at = iterator.first()
        while (at != BreakIterator.DONE) {
            breaks.add(at)
            at = iterator.next()
        }
        return breaks
    }
}
