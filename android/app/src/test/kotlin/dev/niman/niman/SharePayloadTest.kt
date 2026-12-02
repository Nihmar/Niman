package dev.niman.niman

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

/**
 * What a shared file tells Dart about how it arrived (#281): a book opened
 * with Niman is read, one sent to it is converted into notes.
 */
class SharePayloadTest {
    @Test
    fun `a file that was opened says so`() {
        val payload = SharePayload.file("/cache/niman-share/1-Dune.epub", "Dune.epub", true)
        assertEquals("file", payload["type"])
        assertEquals("/cache/niman-share/1-Dune.epub", payload["path"])
        assertEquals("Dune.epub", payload["name"])
        assertEquals("true", payload["opened"])
    }

    @Test
    fun `a file that was sent says nothing of it`() {
        val payload = SharePayload.file("/cache/niman-share/1-Dune.epub", "Dune.epub", false)
        assertFalse(payload.containsKey("opened"))
        assertEquals(3, payload.size)
    }
}
