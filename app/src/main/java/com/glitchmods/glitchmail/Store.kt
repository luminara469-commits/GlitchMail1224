package com.glitchmods.glitchmail

import android.content.Context
import android.content.SharedPreferences
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey

/** Penyimpanan token login (terenkripsi). */
class Store(private val ctx: Context) {
    private val sp: SharedPreferences = try {
        val key = MasterKey.Builder(ctx).setKeyScheme(MasterKey.KeyScheme.AES256_GCM).build()
        EncryptedSharedPreferences.create(
            ctx, "gm_secure", key,
            EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
            EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM
        )
    } catch (e: Exception) {
        // Keystore rusak di beberapa HP: mulai bersih daripada crash.
        ctx.deleteSharedPreferences("gm_secure")
        ctx.getSharedPreferences("gm_plain", Context.MODE_PRIVATE)
    }

    var token: String?
        get() = sp.getString("token", null)
        set(v) { sp.edit().apply { if (v == null) remove("token") else { putString("token", v); putBoolean("welcome_done", false) } }.apply() }

    /**
     * ID perangkat tetap (24 hex) dari ANDROID_ID yang di-hash, dikirim ke server tiap permintaan supaya akun ganda
     * di HP yang sama terdeteksi pada referral (aplikasi tidak punya cookie). Cadangan: ID acak yang disimpan.
     */
    val deviceId: String
        get() {
            sp.getString("device_id", null)?.let { if (it.length == 24) return it }
            val raw = try { android.provider.Settings.Secure.getString(ctx.contentResolver, android.provider.Settings.Secure.ANDROID_ID).orEmpty() } catch (e: Exception) { "" }
            val seed = if (raw.length >= 8) "gm|" + raw else java.util.UUID.randomUUID().toString()
            val id = java.security.MessageDigest.getInstance("SHA-256").digest(seed.toByteArray()).joinToString("") { "%02x".format(it) }.take(24)
            sp.edit().putString("device_id", id).apply()
            return id
        }

    /** Popup sambutan sudah ditampilkan pada login ini (website: sekali per login). */
    var welcomeDone: Boolean
        get() = sp.getBoolean("welcome_done", false)
        set(v) { sp.edit().putBoolean("welcome_done", v).apply() }

    /** Pilihan tema: "auto" (ikut sistem), "dark", atau "light". */
    var theme: String
        get() = sp.getString("theme", "auto") ?: "auto"
        set(v) { sp.edit().putString("theme", v).apply() }

    /** Kode referal dari link undangan aplikasi, disimpan sampai dipakai saat daftar. */
    var pendingRef: String?
        get() = sp.getString("pending_ref", null)
        set(v) { sp.edit().apply { if (v.isNullOrEmpty()) remove("pending_ref") else putString("pending_ref", v) }.apply() }

    var fcmToken: String?
        get() = sp.getString("fcm", null)
        set(v) { sp.edit().apply { if (v == null) remove("fcm") else putString("fcm", v) }.apply() }
}
