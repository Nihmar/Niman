package dev.niman.niman

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper

/**
 * *Keep Niman open*: a foreground service that does nothing but stand, with
 * its notification, so that Android does not count Niman among the apps in
 * the background it closes first. A maker's own killer may close it still.
 *
 * It holds the process, not the processor: there is no wake lock, and Niman's
 * own work stops in the background as it does without it. Swiped away from
 * Recents, Niman closes.
 *
 * What became of it goes into [WidgetDebugLog], which the debug log's export
 * carries: [start] only says that Android took the request.
 */
class KeepOpenService : Service() {
    companion object {
        private const val CHANNEL_ID = "keep_open"
        private const val NOTIFICATION_ID = 0x3014
        private const val EXTRA_NOTICE = "notice"
        private const val EXTRA_CHANNEL = "channel"

        /** After this long the notification is there, or is not coming. */
        private const val LOOK_AFTER_MS = 3000L

        /**
         * Starts the service, or gives its notification new words; false when
         * Android refuses, Niman not being on screen.
         *
         * `startService` and not `startForegroundService`: on screen it is
         * allowed, and it does not close an app that stops the service before
         * it is up.
         */
        fun start(context: Context, notice: String, channel: String): Boolean = try {
            context.startService(
                Intent(context, KeepOpenService::class.java)
                    .putExtra(EXTRA_NOTICE, notice)
                    .putExtra(EXTRA_CHANNEL, channel),
            )
            true
        } catch (e: IllegalStateException) {
            false
        }

        /** Ends the service, and its notification with it. */
        fun stop(context: Context) {
            context.stopService(Intent(context, KeepOpenService::class.java))
        }
    }

    private val main = Handler(Looper.getMainLooper())
    private val look = Runnable { logNotice() }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        try {
            startForeground(
                NOTIFICATION_ID,
                build(
                    intent?.getStringExtra(EXTRA_NOTICE).orEmpty(),
                    intent?.getStringExtra(EXTRA_CHANNEL).orEmpty(),
                ),
            )
            main.removeCallbacks(look)
            main.postDelayed(look, LOOK_AFTER_MS)
        } catch (e: IllegalStateException) {
            // ForegroundServiceStartNotAllowedException: Niman left the screen
            // meanwhile. The next start tries again.
            WidgetDebugLog.log(this, "keep open: refused: $e")
            stopSelf()
        }
        // Started again by Android it would hold a process with no Niman in it.
        return START_NOT_STICKY
    }

    private fun build(notice: String, channel: String): Notification {
        // Made again it takes the name of the app's language now.
        getSystemService(NotificationManager::class.java)?.createNotificationChannel(
            NotificationChannel(CHANNEL_ID, channel, NotificationManager.IMPORTANCE_LOW)
                .apply { setShowBadge(false) },
        )
        val open = packageManager.getLaunchIntentForPackage(packageName)?.let {
            PendingIntent.getActivity(this, 0, it, PendingIntent.FLAG_IMMUTABLE)
        }
        val builder = Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_niman)
            .setContentTitle(notice)
            .setContentIntent(open)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setShowWhen(false)
            .setOngoing(true)
        // Android 12 and later hold a service's notification back for ten
        // seconds, in which Niman opened again seems to have none.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return builder.build()
    }

    /** Writes down whether the notification is up, and what may hide it. */
    private fun logNotice() {
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val shown = manager.activeNotifications.any { it.id == NOTIFICATION_ID }
        val importance = manager.getNotificationChannel(CHANNEL_ID)?.importance
        WidgetDebugLog.log(
            this,
            "keep open: notification ${if (shown) "up" else "missing"}, " +
                "allowed ${manager.areNotificationsEnabled()}, channel importance $importance",
        )
    }

    /** Swiped away from Recents: Niman closes. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        WidgetDebugLog.log(this, "keep open: ended, Niman swiped away")
        stopSelf()
    }

    override fun onDestroy() {
        main.removeCallbacks(look)
        super.onDestroy()
    }
}
