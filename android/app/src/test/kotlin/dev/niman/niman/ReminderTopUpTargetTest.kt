package dev.niman.niman

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * The reminders' background top-up (#1490): the `niman://reminders-topup`
 * target built from the state the foreground records, and the job's period.
 */
class ReminderTopUpTargetTest {
    private fun state(library: String? = "/storage/Work notes", language: String? = "it") =
        JSONObject()
            .also { if (library != null) it.put("library", library) }
            .also { if (language != null) it.put("language", language) }
            .toString()

    @Test
    fun `the target names the library and the language`() {
        val uri = ReminderTopUpTarget.uriString(state())!!
        assertTrue(uri.startsWith("niman://reminders-topup?"))
        // Encoded: a library path with a space survives a query string.
        assertTrue(uri.contains("library=%2Fstorage%2FWork+notes"))
        assertTrue(uri.contains("lg=it"))
    }

    @Test
    fun `a state with no language still has a target`() {
        val uri = ReminderTopUpTarget.uriString(state(language = null))!!
        assertTrue(uri.contains("library="))
        assertTrue(!uri.contains("lg="))
    }

    @Test
    fun `a state that names no library has no target`() {
        assertNull(ReminderTopUpTarget.uriString(state(library = null)))
        assertNull(ReminderTopUpTarget.uriString(state(library = "")))
    }

    @Test
    fun `nothing recorded, or garbage, has no target`() {
        assertNull(ReminderTopUpTarget.uriString(null))
        assertNull(ReminderTopUpTarget.uriString(""))
        assertNull(ReminderTopUpTarget.uriString("not json"))
    }

    @Test
    fun `a JSON null is not a library called null`() {
        val withNull = JSONObject().put("library", JSONObject.NULL).toString()
        assertNull(ReminderTopUpTarget.uriString(withNull))
    }

    @Test
    fun `the host is the one the Dart callback routes`() {
        assertEquals("reminders-topup", ReminderTopUpTarget.HOST)
        assertEquals("reminders_topup", ReminderTopUpTarget.KEY)
    }

    @Test
    fun `the job runs often enough for the window and no more often than WorkManager allows`() {
        // WorkManager's floor is 15 minutes; the window looks fourteen days ahead.
        assertTrue(ReminderTopUpScheduler.PERIOD_HOURS * 60 >= 15)
        assertTrue(ReminderTopUpScheduler.PERIOD_HOURS <= 24)
    }
}
