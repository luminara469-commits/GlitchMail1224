package com.glitchmods.glitchmail

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.core.content.FileProvider
import java.io.File

/**
 * Kartu undangan referral (gambar 800x440), sama dengan "Kartu bagikan" di halaman Referral website.
 * Digambar langsung dengan Canvas Android (tanpa WebView).
 */
object ShareCard {
    fun render(name: String, code: String, link: String): Bitmap {
        val bmp = Bitmap.createBitmap(800, 440, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        p.shader = LinearGradient(0f, 0f, 800f, 440f, 0xFF3A63E8.toInt(), 0xFF8B5CF6.toInt(), Shader.TileMode.CLAMP)
        c.drawRect(0f, 0f, 800f, 440f, p)
        p.shader = null
        p.color = 0x1FFFFFFF
        c.drawCircle(700f, 60f, 150f, p)
        c.drawCircle(80f, 420f, 120f, p)
        p.color = Color.WHITE
        p.typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        p.textSize = 26f
        c.drawText("Glitch Mail", 50f, 70f, p)
        p.textSize = 52f
        c.drawText("Setor Gmail,", 50f, 160f, p)
        c.drawText("dapat saldo!", 50f, 222f, p)
        p.typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
        p.textSize = 24f
        c.drawText("Diundang oleh " + name.take(28), 50f, 275f, p)
        p.color = Color.WHITE
        c.drawRoundRect(RectF(50f, 310f, 750f, 396f), 22f, 22f, p)
        p.color = 0xFF2B3A8F.toInt()
        p.typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        p.textSize = 22f
        c.drawText("Kode: $code", 76f, 345f, p)
        p.typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
        p.textSize = 19f
        c.drawText(if (link.length > 52) link.take(50) + "…" else link, 76f, 376f, p)
        return bmp
    }

    private fun fileOf(ctx: Context, bmp: Bitmap): File {
        val dir = File(ctx.cacheDir, "dl").apply { mkdirs() }
        val f = File(dir, "undangan-glitchmail.png")
        f.outputStream().use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
        return f
    }

    /** Bagikan gambar kartu + teks undangan lewat pemilih aplikasi Android. */
    fun share(ctx: Context, bmp: Bitmap, text: String) {
        val uri = FileProvider.getUriForFile(ctx, ctx.packageName + ".files", fileOf(ctx, bmp))
        val send = Intent(Intent.ACTION_SEND).apply {
            type = "image/png"
            putExtra(Intent.EXTRA_STREAM, uri)
            putExtra(Intent.EXTRA_TEXT, text)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        ctx.startActivity(Intent.createChooser(send, "Bagikan undangan"))
    }

    /** Simpan gambar ke galeri (Pictures/GlitchMail). Android 9 ke bawah: kembali false, pakai Bagikan. */
    fun saveToGallery(ctx: Context, bmp: Bitmap): Boolean {
        if (Build.VERSION.SDK_INT < 29) return false
        val v = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, "undangan-glitchmail-" + System.currentTimeMillis() + ".png")
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/GlitchMail")
        }
        val uri = ctx.contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, v) ?: return false
        ctx.contentResolver.openOutputStream(uri)?.use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) } ?: return false
        return true
    }
}
