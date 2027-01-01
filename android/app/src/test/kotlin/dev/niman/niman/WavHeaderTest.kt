package dev.niman.niman

import org.junit.Assert.assertEquals
import org.junit.Test
import java.nio.ByteBuffer
import java.nio.ByteOrder

/** The header the decoded audio is written under, as the Dart converter reads it. */
class WavHeaderTest {
    private fun read(header: WavHeader, dataBytes: Long): ByteBuffer =
        ByteBuffer.wrap(header.bytes(dataBytes)).order(ByteOrder.LITTLE_ENDIAN)

    private fun ByteBuffer.tag(at: Int) = String(array(), at, 4)

    @Test
    fun sixteenBitStereo() {
        val bytes = read(WavHeader(44100, 2, 16), 4000)
        assertEquals(WavHeader.SIZE, bytes.capacity())
        assertEquals("RIFF", bytes.tag(0))
        assertEquals(4036, bytes.getInt(4))
        assertEquals("WAVE", bytes.tag(8))
        assertEquals("fmt ", bytes.tag(12))
        assertEquals(16, bytes.getInt(16))
        assertEquals(1, bytes.getShort(20).toInt())
        assertEquals(2, bytes.getShort(22).toInt())
        assertEquals(44100, bytes.getInt(24))
        assertEquals(176400, bytes.getInt(28))
        assertEquals(4, bytes.getShort(32).toInt())
        assertEquals(16, bytes.getShort(34).toInt())
        assertEquals("data", bytes.tag(36))
        assertEquals(4000, bytes.getInt(40))
    }

    @Test
    fun floatSamplesSaySo() {
        val bytes = read(WavHeader(48000, 1, 32, float = true), 8)
        assertEquals(3, bytes.getShort(20).toInt())
        assertEquals(4, bytes.getShort(32).toInt())
        assertEquals(32, bytes.getShort(34).toInt())
    }

    @Test
    fun aSizeAWavCannotSayIsUnknown() {
        val bytes = read(WavHeader(44100, 2, 16), 5_000_000_000)
        assertEquals(-1, bytes.getInt(4))
        assertEquals(-1, bytes.getInt(40))
    }
}
