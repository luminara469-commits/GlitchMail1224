package com.glitchmods.glitchmail

import android.content.Context
import android.content.SharedPreferences
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey

/** Penyimpanan token login (terenkripsi). */
class Store(ctx: Context) {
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

    /** Popup sambutan sudah ditampilkan pada login ini (website: sekali per login). */
    var welcomeDone: Boolean
        get() = sp.getBoolean("welcome_done", false)
        set(v) { sp.edit().putBoolean("welcome_done", v).apply() }

    /** Pilihan tema: "auto" (ikut sistem), "dark", atau "light". */
    var theme: String
        get() = sp.getString("theme", "auto") ?: "auto"
        set(v) { sp.edit().putString("theme", v).apply() }

    var fcmToken: String?
        get() = sp.getString("fcm", null)
        set(v) { sp.edit().apply { if (v == null) remove("fcm") else putString("fcm", v) }.apply() }
}
