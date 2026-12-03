package com.glitchmods.glitchmail

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import androidx.activity.viewModels
import androidx.core.content.ContextCompat

class MainActivity : ComponentActivity() {
    private val vm: AppViewModel by viewModels()
    private val askNotif = registerForActivityResult(ActivityResultContracts.RequestPermission()) { }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        Notifs.createChannel(this)
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            askNotif.launch(Manifest.permission.POST_NOTIFICATIONS)
        }
        setContent {
            val sysDark = androidx.compose.foundation.isSystemInDarkTheme()
            val dark = when (vm.themeMode) { "dark" -> true; "light" -> false; else -> sysDark }
            GlitchTheme(vm.fontFamily, dark) { AppRoot(vm) }
        }
        handleGoogleLink(intent)
        handleReferralLink(intent)
        handlePushIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleGoogleLink(intent)
        handleReferralLink(intent)
        handlePushIntent(intent)
    }

    /** Link undangan referal aplikasi: glitchmail://ref?code=KODE atau https://.../r.php?c=KODE -> kode terisi di layar Daftar. */
    private fun handleReferralLink(i: Intent?) {
        val d = i?.data ?: return
        val code = when {
            d.scheme == "glitchmail" && d.host == "ref" -> d.getQueryParameter("code")
            d.scheme == "https" && (d.path ?: "").endsWith("/r.php") -> d.getQueryParameter("c")
            else -> return
        }
        vm.onReferralLink(code)
        i.data = null
    }

    /** Ketuk notifikasi: server menyertakan "url" (mis. history.php, withdrawals.php) -> buka halaman yang sesuai. */
    private fun handlePushIntent(i: Intent?) {
        val u = i?.getStringExtra("url") ?: return
        i.removeExtra("url")
        if (u.isNotBlank()) vm.openFromPush(u)
    }

    /** Dipanggil saat browser mengembalikan hasil login Google: glitchmail://google?ticket=... atau ?error=... */
    private fun handleGoogleLink(i: Intent?) {
        val d = i?.data ?: return
        if (d.scheme == "glitchmail" && d.host == "google") {
            vm.onGoogleReturn(d.getQueryParameter("ticket"), d.getQueryParameter("error"))
            i.data = null
        }
    }
}
