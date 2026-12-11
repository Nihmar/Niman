package dev.niman.niman

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.work.Worker
import androidx.work.WorkerParameters
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * The periodic job that tops the reminders up with the app closed (#1490).
 *
 * The OS keeps a bounded number of alarms, so a library over the cap keeps
 * only the soonest and the window moves on only when the app reconciles.
 * This job (armed by [ReminderTopUpScheduler]) reads what the foreground
 * recorded — the library whose alarms they are and the app's language —
 * and hands the background Dart callback a `niman://reminders-topup` URI,
 * the way the day-change receiver does for the todo widget: Dart reads the
 * library's files and reconciles. With nothing recorded (no reminder is
 * wanted) it does nothing, and starts no engine.
 */
class ReminderTopUpWorker(context: Context, params: WorkerParameters) :
    Worker(context, params) {

    override fun doWork(): Result {
        val state = HomeWidgetPlugin.getData(applicationContext)
            .getString(ReminderTopUpTarget.KEY, null)
        val uri = ReminderTopUpTarget.uriString(state)
        if (uri == null) {
            WidgetDebugLog.log(applicationContext, "reminders top-up: nothing recorded")
            return Result.success()
        }
        WidgetDebugLog.log(applicationContext, "reminders top-up: start")
        val work = Intent(ACTION).setData(Uri.parse(uri))
        WidgetBackgroundWork.enqueue(applicationContext, work)
        return Result.success()
    }

    companion object {
        /** The action of the work's own intent. */
        const val ACTION = "dev.niman.niman.action.REMINDERS_TOP_UP"
    }
}
