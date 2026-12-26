package dev.niman.niman

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The Dart side of [WorkService]: a long job says it starts, how far it is and
 * that it is over, and hears of the notification's Stop (`stop`) and of a
 * service Android took away (`lost`).
 */
class WorkBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {
    companion object {
        /** The Dart-facing channel. */
        const val CHANNEL = "niman/work"

        private const val PERMISSION_REQUEST = 2

        /** The bridge attached to the running engine, for the service. */
        @Volatile
        var current: WorkBridge? = null
            private set
    }

    private val main = Handler(Looper.getMainLooper())
    private var channel: MethodChannel? = null
    private var asked = false

    /** Wires the channel to the Flutter engine. */
    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).apply {
            setMethodCallHandler(this@WorkBridge)
        }
        current = this
    }

    /** The engine is going away, and the job with it. */
    fun detach() {
        WorkService.stop(activity)
        channel?.setMethodCallHandler(null)
        channel = null
        if (current === this) current = null
    }

    /** Tells the job of [event]. */
    fun say(event: String) {
        main.post { channel?.invokeMethod(event, null) }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> {
                askToNotify()
                result.success(WorkService.start(activity, noticeOf(call)))
            }
            "update" -> {
                WorkService.update(activity, noticeOf(call))
                result.success(null)
            }
            "end" -> {
                WorkService.stop(activity)
                call.argument<String>("title")?.let {
                    WorkService.result(activity, it, text(call, "text"), text(call, "channel"))
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** The service runs without the permission too, but nobody sees it. */
    private fun askToNotify() {
        if (asked || Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        asked = true
        val permission = Manifest.permission.POST_NOTIFICATIONS
        if (activity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED) return
        activity.requestPermissions(arrayOf(permission), PERMISSION_REQUEST)
    }

    private fun noticeOf(call: MethodCall) = WorkNotice(
        title = text(call, "title"),
        text = text(call, "text"),
        done = call.argument<Int>("done") ?: 0,
        total = call.argument<Int>("total") ?: 0,
        stop = text(call, "stop"),
        channel = text(call, "channel"),
    )

    private fun text(call: MethodCall, name: String) = call.argument<String>(name) ?: ""
}
