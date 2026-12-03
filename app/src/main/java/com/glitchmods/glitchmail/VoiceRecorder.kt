package com.glitchmods.glitchmail

import android.content.Context
import android.media.MediaRecorder
import android.os.Build
import android.os.SystemClock
import java.io.File

/**
 * Perekam pesan suara (VN) untuk live chat.
 * Format AAC dalam wadah MPEG-4 (.m4a), mono 44,1 kHz 64 kbps: ringan (sekitar 0,5 MB per menit),
 * diterima server (api/chat.php, maks. 3 MB) dan bisa diputar di website maupun aplikasi.
 */
class VoiceRecorder(private val ctx: Context) {
    private var rec: MediaRecorder? = null
    private var file: File? = null
    private var startedAt = 0L

    val isRecording: Boolean get() = rec != null

    /** Mulai merekam. Mengembalikan false bila mikrofon tidak bisa dipakai (sedang dipakai aplikasi lain, dsb). */
    fun start(): Boolean {
        cancel()
        return try {
            val f = File(ctx.cacheDir, "vn_${System.currentTimeMillis()}.m4a")
            @Suppress("DEPRECATION")
            val r = if (Build.VERSION.SDK_INT >= 31) MediaRecorder(ctx) else MediaRecorder()
            r.setAudioSource(MediaRecorder.AudioSource.MIC)
            r.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            r.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            r.setAudioChannels(1)
            r.setAudioSamplingRate(44100)
            r.setAudioEncodingBitRate(64000)
            r.setMaxDuration(MAX_SEC * 1000 + 5000)
            r.setOutputFile(f.absolutePath)
            r.prepare()
            r.start()
            rec = r
            file = f
            startedAt = SystemClock.elapsedRealtime()
            true
        } catch (e: Exception) {
            cancel()
            false
        }
    }

    /** Lama rekaman sejauh ini (milidetik). */
    fun elapsedMs(): Long = if (rec == null) 0L else SystemClock.elapsedRealtime() - startedAt

    /** Tingkat suara saat ini 0..1, untuk animasi gelombang. */
    fun level(): Float = try {
        ((rec?.maxAmplitude ?: 0) / 32767f).coerceIn(0f, 1f)
    } catch (e: Exception) {
        0f
    }

    /** Hentikan dan ambil hasilnya: (isi file, durasi detik). Null bila terlalu pendek atau gagal. */
    fun finish(): Pair<ByteArray, Int>? {
        val r = rec ?: return null
        val f = file
        val ms = elapsedMs()
        rec = null
        file = null
        return try {
            r.stop()
            r.release()
            if (f == null || ms < MIN_MS) {
                f?.delete()
                null
            } else {
                val bytes = f.readBytes()
                f.delete()
                bytes to ((ms + 500) / 1000).toInt().coerceIn(1, 180)
            }
        } catch (e: Exception) {
            try { r.release() } catch (_: Exception) { }
            f?.delete()
            null
        }
    }

    /** Batalkan dan buang rekaman. */
    fun cancel() {
        val r = rec
        val f = file
        rec = null
        file = null
        if (r != null) {
            try { r.stop() } catch (_: Exception) { }
            try { r.release() } catch (_: Exception) { }
        }
        f?.delete()
    }

    companion object {
        /** Batas rekaman, sama dengan website (120 detik). */
        const val MAX_SEC = 120
        const val MIN_MS = 700L
    }
}
