@file:OptIn(androidx.compose.ui.text.ExperimentalTextApi::class)

package com.glitchmods.glitchmail

import android.content.Context
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontVariation
import androidx.compose.ui.text.font.FontWeight
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.OkHttpClient
import okhttp3.Request
import java.io.File

/**
 * Mengunduh font website (Plus Jakarta Sans) sekali lalu menyimpannya di HP, jadi huruf di aplikasi sama dengan website.
 * Bila gagal (tanpa internet), aplikasi memakai font bawaan Android dan mencoba lagi saat dibuka berikutnya.
 */
object FontLoader {
    private val weights = listOf(400, 500, 600, 700, 800)
    private val client = OkHttpClient()
    private const val CSS_URL = "https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"

    suspend fun load(ctx: Context): FontFamily? = withContext(Dispatchers.IO) {
        try {
            val dir = File(ctx.filesDir, "fonts").apply { mkdirs() }
            val files = weights.associateWith { File(dir, "pjs_$it.ttf") }
            if (files.values.any { !it.exists() || it.length() < 1000 }) download(files)
            if (files.values.any { !it.exists() || it.length() < 1000 }) return@withContext null
            FontFamily(
                weights.map { w ->
                    Font(files.getValue(w), FontWeight(w), variationSettings = FontVariation.Settings(FontVariation.weight(w)))
                }
            )
        } catch (e: Exception) {
            null
        }
    }

    private fun download(files: Map<Int, File>) {
        val css = client.newCall(Request.Builder().url(CSS_URL).build()).execute().use { it.body?.string().orEmpty() }
        // satu blok @font-face per bobot (dan per subset); utamakan subset "latin"
        val chosen = HashMap<Int, String>()
        var prevLatin = false
        val parts = css.split("@font-face")
        for ((i, block) in parts.withIndex()) {
            if (i == 0) {
                prevLatin = block.trimEnd().endsWith("/* latin */")
                continue
            }
            val w = Regex("font-weight:\\s*(\\d+)").find(block)?.groupValues?.get(1)?.toIntOrNull()
            val url = Regex("url\\(([^)]+)\\)").find(block)?.groupValues?.get(1)?.trim('\'', '"')
            if (w != null && url != null && (prevLatin || !chosen.containsKey(w))) chosen[w] = url
            // komentar subset untuk blok berikutnya berada di ujung blok ini
            prevLatin = block.trimEnd().endsWith("/* latin */")
        }
        for ((w, f) in files) {
            val url = chosen[w] ?: continue
            if (f.exists() && f.length() > 1000) continue
            client.newCall(Request.Builder().url(url).build()).execute().use { r ->
                val bytes = r.body?.bytes()
                if (r.isSuccessful && bytes != null && bytes.size > 1000) f.writeBytes(bytes)
            }
        }
    }
}
