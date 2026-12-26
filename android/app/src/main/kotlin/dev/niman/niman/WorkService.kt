package dev.niman.niman

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.drawable.Icon
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/** What the notification of a long job says. */
data class WorkNotice(
    val title: String,
    val text: String,
    val done: Int,
    val total: Int,
    val stop: String,
    val channel: String,
)

/**
 * What keeps a long job the user asked for — a conversion of many files —
 * going with Niman in the background: a foreground service of type `dataSync`,
 * whose uses include the export and the processing of local files, under a
 * notification with how far the job is and a Stop.
 *
 * It only holds: the job is Dart's, in the activity's engine, so Niman swiped
 * away ends both. Android gives the type six hours since Niman was last on
 * screen, then [onTimeout]; the job is told through [WorkBridge] and pauses.
 */
class WorkService : Service() {
    companion object {
        private const val CHANNEL_ID = "work"
        private const val NOTIFICATION_ID = 0x3012
        private const val RESULT_ID = 0x3013
        private const val ACTION_STOP = "dev.niman.niman.work.STOP"

        /** As long as Android lets the service run. */
        private const val LONGEST_MS = 6 * 60 * 60 * 1000L

        /** What to show; null once the job is over. */
        private var notice: WorkNotice? = null

        @Volatile
        private var running: WorkService? = null

        /** Starts the service; false when Android refuses it. */
        fun start(context: Context, notice: WorkNotice): Boolean {
            this.notice = notice
            return try {
                context.startForegroundService(Intent(context, WorkService::class.java))
                true
            } catch (e: IllegalStateException) {
                // ForegroundServiceStartNotAllowedException: asked for from
                // the background.
                false
            } catch (e: SecurityException) {
                false
            }
        }

        /** Shows [notice] in the place of the last one, while there is one. */
        fun update(context: Context, notice: WorkNotice) {
            if (running == null) return
            this.notice = notice
            manager(context)?.notify(NOTIFICATION_ID, build(context, notice))
        }

        /** The job is over: ends the service, and its notification with it. */
        fun stop(context: Context) {
            // A service still starting finds nothing to show, and ends itself.
            notice = null
            if (running != null) context.stopService(Intent(context, WorkService::class.java))
        }

        /** Says how the job went, to who is not looking at Niman. */
        fun result(context: Context, title: String, text: String, channel: String) {
            manager(context)?.notify(
                RESULT_ID,
                builder(context, channel)
                    .setContentTitle(title)
                    .setContentText(text)
                    .setAutoCancel(true)
                    .build(),
            )
        }

        /** Niman is on screen, where the job says by itself how it went. */
        fun clearResult(context: Context) {
            manager(context)?.cancel(RESULT_ID)
        }

        private fun manager(context: Context) =
            context.getSystemService(NotificationManager::class.java)

        private fun builder(context: Context, channel: String): Notification.Builder {
            // Made again it takes the name of the app's language now.
            manager(context)?.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, channel, NotificationManager.IMPORTANCE_LOW)
                    .apply { setShowBadge(false) },
            )
            val open = context.packageManager.getLaunchIntentForPackage(context.packageName)?.let {
                PendingIntent.getActivity(context, 0, it, PendingIntent.FLAG_IMMUTABLE)
            }
            return Notification.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_niman)
                .setContentIntent(open)
        }

        private fun build(context: Context, notice: WorkNotice): Notification {
            val stop = PendingIntent.getService(
                context,
                0,
                Intent(context, WorkService::class.java).setAction(ACTION_STOP),
                PendingIntent.FLAG_IMMUTABLE,
            )
            val icon = Icon.createWithResource(
                context,
                android.R.drawable.ic_menu_close_clear_cancel,
            )
            val builder = builder(context, notice.channel)
                .setContentTitle(notice.title)
                .setContentText(notice.text)
                .setProgress(notice.total, notice.done, notice.total <= 1)
                .setCategory(Notification.CATEGORY_PROGRESS)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .addAction(Notification.Action.Builder(icon, notice.stop, stop).build())
            // One file is done before anybody reads a notification of it:
            // Android waits a few seconds, and shows none.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_DEFERRED)
            }
            return builder.build()
        }
    }

    /** With the screen off a service alone does not keep the processor awake. */
    private var awake: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            WorkBridge.current?.say("stop")
            // The job ends the service when it has stopped.
            if (running == null) stopSelf()
            return START_NOT_STICKY
        }
        val shown = notice
        try {
            startForeground(
                NOTIFICATION_ID,
                build(this, shown ?: WorkNotice("", "", 0, 0, "", "")),
                ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
            )
        } catch (e: IllegalStateException) {
            // The six hours are used up.
            WorkBridge.current?.say("lost")
            stopSelf()
            return START_NOT_STICKY
        }
        if (shown == null) {
            // The job was over before the service was up.
            stopSelf()
            return START_NOT_STICKY
        }
        running = this
        if (awake == null) {
            awake = getSystemService(PowerManager::class.java)
                ?.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "niman:work")
                ?.apply { acquire(LONGEST_MS) }
        }
        return START_NOT_STICKY
    }

    /** The six hours are over: Android closes an app that does not stop. */
    override fun onTimeout(startId: Int, fgsType: Int) {
        WorkBridge.current?.say("lost")
        stopSelf()
    }

    /** Swiped away from Recents: the job goes with Niman. */
    override fun onTaskRemoved(rootIntent: Intent?) = stopSelf()

    override fun onDestroy() {
        if (running === this) running = null
        awake?.let { if (it.isHeld) it.release() }
        awake = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }
}
