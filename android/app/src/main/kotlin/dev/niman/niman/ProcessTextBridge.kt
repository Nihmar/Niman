package dev.niman.niman

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/**
 * The apps that take a selection's text (`ACTION_PROCESS_TEXT`), for the
 * selection bar's *Other apps*.
 *
 * Flutter's own toolbar lists them by the label the system resolves alone,
 * which is a class's name where an app gives none, and without their icons.
 * `list` answers `{package, activity, label, appLabel, icon}` for each —
 * the label chosen by [ProcessTextLabel], the icon a PNG — read off the main
 * thread; `open` hands `text` to one of them, read-only, and answers false
 * when it is gone or will not take it.
 */
class ProcessTextBridge(private val activity: Activity) :
    MethodChannel.MethodCallHandler {

    companion object {
        /** The Dart-facing channel. */
        const val CHANNEL = "niman/process_text"

        /** What an icon is drawn at in the list, in dp. */
        private const val ICON_DP = 32

        /** The most an icon measures on a side, in pixels. */
        private const val ICON_MAX_PX = 128
    }

    private var channel: MethodChannel? = null

    /** Wires the channel to the Flutter engine. */
    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).apply {
            setMethodCallHandler(this@ProcessTextBridge)
        }
    }

    /** Drops the channel (the engine is going away). */
    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "list" -> {
                val main = Handler(Looper.getMainLooper())
                Thread {
                    val apps = runCatching { list() }
                    main.post {
                        apps.fold(result::success) {
                            result.error("list-failed", it.toString(), null)
                        }
                    }
                }.start()
            }
            "open" -> result.success(
                open(
                    call.argument("package"),
                    call.argument("activity"),
                    call.argument("text"),
                ),
            )
            else -> result.notImplemented()
        }
    }

    private fun intent() = Intent(Intent.ACTION_PROCESS_TEXT).setType("text/plain")

    private fun list(): List<Map<String, Any?>> {
        val packages = activity.packageManager
        val side = (ICON_DP * activity.resources.displayMetrics.density).toInt()
            .coerceIn(1, ICON_MAX_PX)
        return packages.queryIntentActivities(intent(), 0)
            .filter(::launchable)
            .map { found ->
                val info = found.activityInfo
                val app = info.applicationInfo.loadLabel(packages).toString()
                mapOf(
                    "package" to info.packageName,
                    "activity" to info.name,
                    "label" to ProcessTextLabel.choose(
                        found.loadLabel(packages).toString(),
                        info.name,
                        app,
                    ),
                    "appLabel" to app,
                    // One app's broken icon is not the list's failure.
                    "icon" to runCatching { png(found.loadIcon(packages), side) }.getOrNull(),
                )
            }
    }

    /** Whether Niman may start [found]: another app's, open to it. */
    private fun launchable(found: ResolveInfo): Boolean {
        val info = found.activityInfo ?: return false
        return info.exported &&
            info.packageName != activity.packageName &&
            (info.permission == null ||
                activity.checkSelfPermission(info.permission) ==
                PackageManager.PERMISSION_GRANTED)
    }

    /** [icon] drawn [side] pixels square, as a PNG. */
    private fun png(icon: Drawable, side: Int): ByteArray {
        val bitmap = Bitmap.createBitmap(side, side, Bitmap.Config.ARGB_8888)
        try {
            icon.setBounds(0, 0, side, side)
            icon.draw(Canvas(bitmap))
            val bytes = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, bytes)
            return bytes.toByteArray()
        } finally {
            bitmap.recycle()
        }
    }

    private fun open(target: String?, name: String?, text: String?): Boolean {
        if (target == null || name == null || text.isNullOrEmpty()) return false
        val intent = intent()
            .setComponent(ComponentName(target, name))
            .putExtra(Intent.EXTRA_PROCESS_TEXT, text)
            .putExtra(Intent.EXTRA_PROCESS_TEXT_READONLY, true)
        return try {
            activity.startActivity(intent)
            true
        } catch (e: RuntimeException) {
            // The app is gone (`ActivityNotFoundException`), closed to Niman
            // (`SecurityException`), or the selection is too long for the
            // system to carry between apps (`TransactionTooLargeException`,
            // wrapped).
            false
        }
    }
}
