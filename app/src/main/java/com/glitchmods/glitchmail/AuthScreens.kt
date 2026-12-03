package com.glitchmods.glitchmail

import android.app.Activity
import android.content.Context
import android.content.ContextWrapper
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CardGiftcard
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Visibility
import androidx.compose.material.icons.filled.VisibilityOff
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay

/** Pintu layar sebelum masuk: Masuk, Daftar, Verifikasi email, Lupa password (semua lewat API website). */
@Composable
fun AuthScreen(vm: AppViewModel) {
    BackHandler(enabled = vm.authMode != AuthMode.Login) {
        vm.setAuthMode(if (vm.authMode == AuthMode.ForgotReset) AuthMode.ForgotEmail else AuthMode.Login)
    }
    when (vm.authMode) {
        AuthMode.Login -> LoginScreen(vm)
        AuthMode.Register -> RegisterScreen(vm)
        AuthMode.Verify -> VerifyScreen(vm)
        AuthMode.ForgotEmail -> ForgotEmailScreen(vm)
        AuthMode.ForgotReset -> ForgotResetScreen(vm)
    }
}

@Composable
private fun AuthShell(title: String, lead: String, content: @Composable () -> Unit) {
    Column(
        Modifier.fillMaxSize().systemBarsPadding().verticalScroll(rememberScrollState()).padding(24.dp),
        verticalArrangement = Arrangement.Center, horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        FloatingLogo(72.dp)
        Spacer(Modifier.height(16.dp))
        Text(title, fontSize = 22.sp, fontWeight = FontWeight.ExtraBold, color = GM.Ink, modifier = Modifier.rise(1))
        Text(lead, color = GM.Mute, modifier = Modifier.rise(1))
        Spacer(Modifier.height(24.dp))
        GCard(Modifier.rise(2)) { content() }
    }
}

@Composable
private fun PassField(value: String, onChange: (String) -> Unit, label: String) {
    var show by remember { mutableStateOf(false) }
    GField(
        value, onChange, label, icon = Icons.Filled.Lock, keyboard = KeyboardType.Password,
        trailing = {
            IconButton(onClick = { show = !show }) {
                Icon(if (show) Icons.Filled.VisibilityOff else Icons.Filled.Visibility, "Tampilkan password")
            }
        },
        visual = if (show) VisualTransformation.None else PasswordVisualTransformation(),
    )
}

@Composable
private fun Messages(vm: AppViewModel) {
    vm.authInfo?.let {
        Spacer(Modifier.height(12.dp))
        Notice(it, GM.TileGreen)
    }
    vm.loginError?.let {
        Spacer(Modifier.height(12.dp))
        Text(it, color = GM.Rose, fontSize = 13.sp)
    }
}

@Composable
private fun GoogleButton(vm: AppViewModel, label: String, ref: String = "") {
    if (vm.googleClientId == null) return
    val ctx = LocalContext.current
    var host: Context = ctx
    while (host is ContextWrapper && host !is Activity) host = host.baseContext
    val activity = host as? Activity
    Spacer(Modifier.height(14.dp))
    Row(verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.weight(1f).height(1.dp).background(GM.Line))
        Text("  atau  ", color = GM.Mute, fontSize = 12.sp)
        Box(Modifier.weight(1f).height(1.dp).background(GM.Line))
    }
    Spacer(Modifier.height(14.dp))
    OutlinedButton(
        onClick = { activity?.let { vm.loginWithGoogle(it, ref) } }, enabled = !vm.loginBusy,
        modifier = Modifier.fillMaxWidth().height(52.dp), shape = RoundedCornerShape(16.dp), border = BorderStroke(1.dp, GM.Line),
    ) {
        Box(Modifier.size(24.dp).clip(CircleShape).background(GM.Card), contentAlignment = Alignment.Center) {
            Text("G", color = Color(0xFF4285F4), fontWeight = FontWeight.ExtraBold, fontSize = 16.sp)
        }
        Spacer(Modifier.width(10.dp))
        Text(label, color = GM.Ink, fontWeight = FontWeight.Bold)
    }
}

/** Hitung mundur untuk tombol "Kirim ulang kode" (jeda 60 detik, sama seperti website). */
@Composable
private fun rememberCooldown(trigger: Any?): Int {
    var left by remember(trigger) { mutableStateOf(60) }
    LaunchedEffect(trigger, left) {
        if (left > 0) {
            delay(1000)
            left--
        }
    }
    return left
}

/* ---------- Daftar ---------- */

@Composable
fun RegisterScreen(vm: AppViewModel) {
    var name by rememberSaveable { mutableStateOf("") }
    var email by rememberSaveable { mutableStateOf("") }
    var pass by rememberSaveable { mutableStateOf("") }
    var ref by rememberSaveable { mutableStateOf(vm.pendingRef.orEmpty()) }
    // Link undangan dibuka saat layar Daftar sudah tampil: isi kolom otomatis.
    LaunchedEffect(vm.pendingRef) { vm.pendingRef?.let { ref = it } }
    AuthShell("Buat akun panel", "Daftar gratis dan mulai setor dalam hitungan menit.") {
        GField(name, { name = it }, "Nama", icon = Icons.Filled.Person)
        Spacer(Modifier.height(12.dp))
        GField(email, { email = it }, "Email panel", icon = Icons.Filled.Email, keyboard = KeyboardType.Email)
        Spacer(Modifier.height(12.dp))
        PassField(pass, { pass = it }, "Password panel (min. 8 karakter)")
        Spacer(Modifier.height(12.dp))
        GField(ref, { ref = it.filter { c -> c.isLetterOrDigit() }.take(12) }, "Kode referral (opsional)", icon = Icons.Filled.CardGiftcard)
        if (vm.pendingRef != null && vm.pendingRef == ref) {
            Spacer(Modifier.height(6.dp))
            Text("Kode dari link undangan sudah terisi otomatis.", color = GM.Mute, fontSize = 12.sp)
        }
        Messages(vm)
        Spacer(Modifier.height(16.dp))
        val ok = name.isNotBlank() && email.isNotBlank() && pass.length >= 8
        GButton(if (vm.loginBusy) "Memproses..." else "Daftar", enabled = !vm.loginBusy && ok) { vm.register(name, email, pass, ref) }
        GoogleButton(vm, "Daftar dengan Google", ref)
        Spacer(Modifier.height(8.dp))
        TextButton(onClick = { vm.setAuthMode(AuthMode.Login) }, modifier = Modifier.fillMaxWidth()) { Text("Sudah punya akun? Masuk") }
    }
}

/* ---------- Verifikasi email saat daftar ---------- */

@Composable
fun VerifyScreen(vm: AppViewModel) {
    var code by rememberSaveable { mutableStateOf("") }
    val cd = rememberCooldown(vm.authEmail)
    AuthShell("Verifikasi email", "Kami mengirim kode 6 digit ke ${vm.authEmail}. Cek juga folder spam.") {
        GField(code, { code = it.filter { c -> c.isDigit() }.take(6) }, "Kode verifikasi (6 digit)", keyboard = KeyboardType.Number)
        Messages(vm)
        Spacer(Modifier.height(16.dp))
        GButton(if (vm.loginBusy) "Memproses..." else "Verifikasi & Buat Akun", enabled = !vm.loginBusy && code.length == 6) { vm.verifyRegister(code) }
        Spacer(Modifier.height(8.dp))
        TextButton(onClick = { vm.resendRegisterCode() }, enabled = !vm.loginBusy && cd == 0, modifier = Modifier.fillMaxWidth()) {
            Text(if (cd > 0) "Kirim ulang kode ($cd dtk)" else "Kirim ulang kode")
        }
        TextButton(onClick = { vm.setAuthMode(AuthMode.Register) }, modifier = Modifier.fillMaxWidth()) { Text("Ganti email / daftar ulang") }
    }
}

/* ---------- Lupa password ---------- */

@Composable
fun ForgotEmailScreen(vm: AppViewModel) {
    var email by rememberSaveable { mutableStateOf(vm.authEmail) }
    AuthShell("Lupa password", "Masukkan email akunmu. Kami kirim kode untuk membuat password baru.") {
        GField(email, { email = it }, "Email panel", icon = Icons.Filled.Email, keyboard = KeyboardType.Email)
        Messages(vm)
        Spacer(Modifier.height(16.dp))
        GButton(if (vm.loginBusy) "Memproses..." else "Kirim kode", enabled = !vm.loginBusy && email.isNotBlank()) { vm.forgotSend(email) }
        Spacer(Modifier.height(8.dp))
        TextButton(onClick = { vm.setAuthMode(AuthMode.Login) }, modifier = Modifier.fillMaxWidth()) { Text("Kembali masuk") }
    }
}

@Composable
fun ForgotResetScreen(vm: AppViewModel) {
    var code by rememberSaveable { mutableStateOf("") }
    var p1 by rememberSaveable { mutableStateOf("") }
    var p2 by rememberSaveable { mutableStateOf("") }
    val cd = rememberCooldown(vm.authEmail)
    AuthShell("Buat password baru", "Jika ${vm.authEmail} terdaftar, kode 6 digit sudah dikirim. Cek juga folder spam.") {
        GField(code, { code = it.filter { c -> c.isDigit() }.take(6) }, "Kode verifikasi (6 digit)", keyboard = KeyboardType.Number)
        Spacer(Modifier.height(12.dp))
        PassField(p1, { p1 = it }, "Password baru (min. 8 karakter)")
        Spacer(Modifier.height(12.dp))
        PassField(p2, { p2 = it }, "Ulangi password baru")
        Messages(vm)
        Spacer(Modifier.height(16.dp))
        GButton(if (vm.loginBusy) "Memproses..." else "Simpan password baru", enabled = !vm.loginBusy && code.length == 6 && p1.isNotEmpty()) {
            vm.forgotReset(code, p1, p2)
        }
        Spacer(Modifier.height(8.dp))
        TextButton(onClick = { vm.forgotResend() }, enabled = !vm.loginBusy && cd == 0, modifier = Modifier.fillMaxWidth()) {
            Text(if (cd > 0) "Kirim ulang kode ($cd dtk)" else "Kirim ulang kode")
        }
        TextButton(onClick = { vm.setAuthMode(AuthMode.Login) }, modifier = Modifier.fillMaxWidth()) { Text("Kembali masuk") }
    }
}
