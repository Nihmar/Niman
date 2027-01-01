package dev.niman.niman

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * `niman/audio`: `decodeToWav` takes a `source` and a `target` path and
 * answers once the WAV is written, as the Apple platforms' does. Transcribing
 * a clip that is not a WAV asks for it (docs/records/transcription.md).
 */
class AudioBridge : MethodChannel.MethodCallHandler {

    companion object {
        /** The Dart-facing channel. */
        const val CHANNEL = "niman/audio"
    }

    private val main = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var worker: ExecutorService? = null

    /** Wires the channel to the Flutter engine. */
    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).apply {
            setMethodCallHandler(this@AudioBridge)
        }
    }

    /** Drops the channel (the engine is going away). */
    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        worker?.shutdown()
        worker = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "decodeToWav") return result.notImplemented()
        val source = call.argument<String>("source")
        val target = call.argument<String>("target")
        if (source == null || target == null) {
            return result.error("arguments", "source and target are needed", null)
        }
        val thread = worker ?: Executors.newSingleThreadExecutor().also { worker = it }
        thread.execute {
            // A codec fails with its own unchecked exceptions, a file with
            // checked ones: every one is the clip's failure, not the app's.
            val failure = try {
                AudioDecoder.decodeToWav(File(source), File(target))
                null
            } catch (error: Exception) {
                error
            }
            main.post {
                if (failure == null) result.success(null)
                else result.error("decode", failure.message ?: failure.toString(), null)
            }
        }
    }
}
