package dev.niman.niman

import android.content.Context
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import java.util.concurrent.TimeUnit

/**
 * Arms the periodic reminders top-up (#1490).
 *
 * WorkManager keeps the job across reboots and updates, runs it when the
 * system allows (Doze and standby defer it, which is fine: the window it
 * slides is fourteen days wide), and needs no permission. Arming is
 * idempotent (`KEEP`: an armed job is left as it is), so the activity calls
 * it on every start; the job itself does nothing while no reminder is
 * wanted.
 */
object ReminderTopUpScheduler {
    /** The name the one job is armed under. */
    const val WORK_NAME = "reminders_top_up"

    /**
     * How often the job runs. Twice a day: a library over the alarm cap
     * keeps its soonest alarms, and each run adds the days that came into
     * the window since — far inside the fourteen the window looks ahead.
     * WorkManager's own floor is 15 minutes.
     */
    const val PERIOD_HOURS = 12L

    /** Arms the job unless it already is. */
    fun schedule(context: Context) {
        val request = PeriodicWorkRequestBuilder<ReminderTopUpWorker>(
            PERIOD_HOURS,
            TimeUnit.HOURS,
        ).build()
        WorkManager.getInstance(context).enqueueUniquePeriodicWork(
            WORK_NAME,
            ExistingPeriodicWorkPolicy.KEEP,
            request,
        )
    }
}
