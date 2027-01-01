package dev.niman.niman

import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import java.io.File
import java.io.FileInputStream
import java.io.IOException
import java.io.RandomAccessFile

/**
 * Audio in any format the system decodes, written out as a WAV (the
 * counterpart of `packages/niman_apple`'s `AudioDecoder.swift`).
 *
 * The WAV keeps the source's rate and channels: the app's Dart resampler
 * takes it from there to whisper's 16 kHz mono, the path a recorded clip
 * takes. It is written a buffer at a time, so memory does not grow with the
 * clip.
 */
object AudioDecoder {
    /** How long one wait for a buffer of the codec is. */
    private const val WAIT_US = 10_000L

    /** A codec that gives and takes nothing for this long is stuck. */
    private const val STALL_NS = 15_000_000_000L

    /** Decodes the first audio track of [source] into [target]. */
    fun decodeToWav(source: File, target: File) {
        val extractor = MediaExtractor()
        try {
            FileInputStream(source).use { extractor.setDataSource(it.fd) }
            val track = (0 until extractor.trackCount).firstOrNull {
                mimeOf(extractor.getTrackFormat(it)).startsWith("audio/")
            } ?: throw IOException("no audio track")
            extractor.selectTrack(track)
            val format = extractor.getTrackFormat(track)
            val codec = MediaCodec.createDecoderByType(mimeOf(format))
            try {
                codec.configure(format, null, null, 0)
                codec.start()
                RandomAccessFile(target, "rw").use { drain(extractor, codec, it) }
            } finally {
                codec.release()
            }
        } finally {
            extractor.release()
        }
    }

    private fun drain(extractor: MediaExtractor, codec: MediaCodec, out: RandomAccessFile) {
        val info = MediaCodec.BufferInfo()
        var header: WavHeader? = null
        var written = 0L
        var fed = false
        var moved = System.nanoTime()
        out.setLength(0)
        out.write(ByteArray(WavHeader.SIZE))
        while (true) {
            if (!fed) {
                val index = codec.dequeueInputBuffer(WAIT_US)
                if (index >= 0) {
                    val size = extractor.readSampleData(codec.getInputBuffer(index)!!, 0)
                    fed = size < 0
                    if (fed) {
                        codec.queueInputBuffer(
                            index, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM,
                        )
                    } else {
                        codec.queueInputBuffer(index, 0, size, extractor.sampleTime, 0)
                        extractor.advance()
                    }
                    moved = System.nanoTime()
                }
            }
            val index = codec.dequeueOutputBuffer(info, WAIT_US)
            if (index >= 0) {
                if (info.size > 0) {
                    // The buffer's own format, not the track's: HE-AAC comes
                    // out at twice the rate its track names.
                    val now = headerOf(codec.getOutputFormat(index))
                    if (header != null && header != now) {
                        throw IOException("the format changes along the file")
                    }
                    header = now
                    // Its position and limit are the codec's, on the samples.
                    val samples = codec.getOutputBuffer(index)!!
                    while (samples.hasRemaining()) written += out.channel.write(samples)
                }
                codec.releaseOutputBuffer(index, false)
                moved = System.nanoTime()
                if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) break
            } else if (System.nanoTime() - moved > STALL_NS) {
                throw IOException("the decoder stopped answering")
            }
        }
        val done = header ?: throw IOException("no audio in the track")
        out.seek(0)
        out.write(done.bytes(written))
    }

    private fun headerOf(format: MediaFormat): WavHeader {
        val encoding = format.getInteger(
            MediaFormat.KEY_PCM_ENCODING, AudioFormat.ENCODING_PCM_16BIT,
        )
        // 21 and 22 are `ENCODING_PCM_24BIT_PACKED` and `_32BIT`, named
        // since API 31.
        val bits = when (encoding) {
            AudioFormat.ENCODING_PCM_8BIT -> 8
            AudioFormat.ENCODING_PCM_16BIT -> 16
            21 -> 24
            22, AudioFormat.ENCODING_PCM_FLOAT -> 32
            else -> throw IOException("PCM encoding $encoding")
        }
        return WavHeader(
            sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE),
            channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT),
            bits = bits,
            float = encoding == AudioFormat.ENCODING_PCM_FLOAT,
        )
    }

    private fun mimeOf(format: MediaFormat): String =
        format.getString(MediaFormat.KEY_MIME) ?: ""
}
