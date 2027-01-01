package dev.niman.niman

import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * The 44 bytes before the samples of a WAV, for the PCM a decoder gives:
 * 16-bit as a rule, and 8, 24, 32-bit or float where its output format says
 * so. The app's Dart converter reads every one of them.
 */
data class WavHeader(
    val sampleRate: Int,
    val channels: Int,
    val bits: Int,
    val float: Boolean = false,
) {
    /**
     * The header of [dataBytes] of samples. A size past what a WAV can say
     * (4 GB, some six hours of 44.1 kHz stereo) is written as unknown: the
     * converter then reads to the end of the file.
     */
    fun bytes(dataBytes: Long): ByteArray {
        val frame = channels * bits / 8
        val data = if (dataBytes > MAX_DATA) UNKNOWN else dataBytes
        val riff = if (data == UNKNOWN) UNKNOWN else data + SIZE - 8
        return ByteBuffer.allocate(SIZE).order(ByteOrder.LITTLE_ENDIAN)
            .put("RIFF".toByteArray()).putInt(riff.toInt())
            .put("WAVEfmt ".toByteArray()).putInt(16)
            .putShort(if (float) 3 else 1)
            .putShort(channels.toShort())
            .putInt(sampleRate)
            .putInt(sampleRate * frame)
            .putShort(frame.toShort())
            .putShort(bits.toShort())
            .put("data".toByteArray()).putInt(data.toInt())
            .array()
    }

    companion object {
        /** The header's length. */
        const val SIZE = 44

        private const val UNKNOWN = 0xFFFFFFFFL
        private const val MAX_DATA = UNKNOWN - SIZE
    }
}
