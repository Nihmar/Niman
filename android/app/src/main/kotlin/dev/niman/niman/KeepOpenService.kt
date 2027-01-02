package dev.niman.niman

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.IBinder

/**
 * *Keep Niman open*: a foreground service that does nothing but stand, with
 * its notification, so that Android does not count Niman among the apps in
 * the background it closes first. A maker's own killer may close it still.
 *
 * It holds the process, not the processor: there is no wake lock, and Niman's
 * own work stops in the background as it does without it. Swiped away from
 * Recents, Niman closes.
 */
class KeepOpenService : Service() {
    companion object {
        private const val CHANNEL_ID = "keep_open"
        private const val NOTIFICATION_ID = 0x3014
        private const val EXTRA_NOTICE = "notice"
        private const val EXTRA_CHANNEL = "channel"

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
        } catch (e: IllegalStateException) {
            // ForegroundServiceStartNotAllowedException: Niman left the screen
            // meanwhile. The next start tries again.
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
        return Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_niman)
            .setContentTitle(notice)
            .setContentIntent(open)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setShowWhen(false)
            .setOngoing(true)
            .build()
    }

    /** Swiped away from Recents: Niman closes. */
    override fun onTaskRemoved(rootIntent: Intent?) = stopSelf()
}
