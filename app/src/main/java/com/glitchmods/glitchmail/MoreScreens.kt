package com.glitchmods.glitchmail

import android.content.Intent
import androidx.compose.ui.graphics.Color
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.filled.AdminPanelSettings
import androidx.compose.material.icons.filled.Forum
import androidx.compose.material.icons.filled.CameraAlt
import androidx.activity.result.contract.ActivityResultContracts
import androidx.activity.compose.rememberLauncherForActivityResult
import android.net.Uri
import android.widget.Toast
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountBalanceWallet
import androidx.compose.material.icons.filled.CalendarMonth
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.ExitToApp
import androidx.compose.material.icons.filled.Group
import androidx.compose.material.icons.filled.Help
import androidx.compose.material.icons.filled.History
import androidx.compose.material.icons.filled.LocalOffer
import androidx.compose.material.icons.filled.MarkEmailRead
import androidx.compose.material.icons.filled.MenuBook
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Send
import androidx.compose.material.icons.filled.TrackChanges
import androidx.compose.material.icons.filled.Whatshot
import androidx.compose.material.icons.filled.DarkMode
import androidx.compose.material.icons.filled.SwapHoriz
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import org.json.JSONObject

/* ---------- Misi & Streak ---------- */

@Composable
fun MisiScreen(vm: AppViewModel, onBack: () -> Unit) {
    val m = vm.data["misi"]?.optJSONObject("mission")
    SubScaffold("Misi & Streak", onBack) {
        if (m == null) {
            SkeletonList(2, 160.dp)
        } else {
            val dailyOn = m.optBoolean("daily_on")
            val streakOn = m.optBoolean("streak_on")
            if (!dailyOn && !streakOn) GCard { EmptyState(Icons.Filled.TrackChanges, "Belum ada misi aktif. Nantikan dari Owner!") }
            if (dailyOn) {
                val n = m.optInt("daily_n").coerceAtLeast(1)
                val today = m.optInt("today")
                val done = m.optBoolean("daily_done")
                GCard(Modifier.rise(0)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Tile(Icons.Filled.CalendarMonth, GM.TileBlue, 40.dp)
                        Spacer(Modifier.width(12.dp))
                        Text("Misi harian", fontWeight = FontWeight.ExtraBold, color = GM.Ink, fontSize = 16.sp)
                    }
                    Spacer(Modifier.height(10.dp))
                    Text("Dapatkan $n setoran disetujui hari ini → bonus ${rp(m.optLong("daily_bonus"))}", color = GM.Ink2, fontSize = 13.sp)
                    Spacer(Modifier.height(10.dp))
                    AnimBar(today.toFloat() / n)
                    Text("$today / $n hari ini", color = GM.Mute, fontSize = 12.sp, modifier = Modifier.padding(top = 6.dp))
                    Spacer(Modifier.height(12.dp))
                    GButton(if (done) "Sudah diklaim hari ini" else "Klaim bonus", enabled = !done && today >= n && !vm.busy) {
                        vm.act("misi_claim", JSONObject().put("claim", "daily"), refresh = listOf("misi"), successTitle = "Bonus diklaim")
                    }
                }
            }
            if (streakOn) {
                val days = m.optInt("streak_days").coerceAtLeast(1)
                val streak = m.optInt("streak")
                val r = streak % days
                val cur = if (r != 0) r else if (streak >= days) days else 0
                GCard(Modifier.rise(1)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Tile(Icons.Filled.Whatshot, GM.TileAmber, 40.dp)
                        Spacer(Modifier.width(12.dp))
                        Text("Streak harian", fontWeight = FontWeight.ExtraBold, color = GM.Ink, fontSize = 16.sp)
                    }
                    Spacer(Modifier.height(10.dp))
                    Text("Ada setoran disetujui $days hari berturut-turut → bonus ${rp(m.optLong("streak_bonus"))}", color = GM.Ink2, fontSize = 13.sp)
                    Spacer(Modifier.height(10.dp))
                    AnimBar(cur.toFloat() / days)
                    Text("Streak kamu sekarang: $streak hari. Streak putus kalau satu hari tanpa setoran disetujui.", color = GM.Mute, fontSize = 12.sp, modifier = Modifier.padding(top = 6.dp))
                    Spacer(Modifier.height(12.dp))
                    GButton(if (m.optBoolean("streak_can")) "Klaim bonus streak" else "Belum tercapai", enabled = m.optBoolean("streak_can") && !vm.busy) {
                        vm.act("misi_claim", JSONObject().put("claim", "streak"), refresh = listOf("misi"), successTitle = "Bonus diklaim")
                    }
                }
            }
        }
    }
}

/* ---------- Tarik terjadwal ---------- */

@Composable
fun AutoWdScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["autowd"]
    SubScaffold("Tarik Terjadwal", onBack) {
        Box(Modifier.rise(0)) { Hero(Icons.Filled.CalendarMonth, "Tarik Terjadwal", "Saldo otomatis diajukan tarik tiap tanggal pilihanmu.", GM.TileGreen) }
        if (d == null) {
            SkeletonBlock(300.dp)
        } else {
            if (!d.optBoolean("feature_on")) Notice("Fitur ini sedang dimatikan oleh Owner.", GM.TileAmber)
            AutoWdForm(vm, d)
        }
    }
}

@Composable
private fun AutoWdForm(vm: AppViewModel, d: JSONObject) {
    val methods = d.optJSONArray("methods").strs()
    val cfg = d.optJSONObject("config")
    var method by remember(d) { mutableStateOf(cfg?.optString("method")?.takeIf { it in methods } ?: methods.firstOrNull() ?: "") }
    var account by remember(d) { mutableStateOf(cfg?.optString("account") ?: "") }
    var accountName by remember(d) { mutableStateOf(cfg?.optString("account_name") ?: "") }
    var day by remember(d) { mutableStateOf((cfg?.optInt("day") ?: 1).toString()) }
    var minAmt by remember(d) { mutableStateOf((cfg?.optInt("min_amount") ?: d.optInt("min_withdraw")).toString()) }

    GCard(Modifier.rise(1)) {
        if (cfg != null && cfg.optBoolean("is_on")) {
            Notice("Aktif: tiap tanggal ${cfg.optInt("day")} bila saldo ≥ ${rp(cfg.optLong("min_amount"))} ke ${cfg.optString("method")} ${cfg.optString("account")}${cfg.optString("account_name").takeIf { it.isNotBlank() }?.let { " a.n. $it" } ?: ""}.", GM.TileGreen)
            Spacer(Modifier.height(12.dp))
        }
        Text("Metode", fontWeight = FontWeight.Bold, color = GM.Ink2, fontSize = 13.sp)
        Spacer(Modifier.height(6.dp))
        Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            methods.forEach { m -> ChoiceChip(m, method == m) { method = m } }
        }
        Spacer(Modifier.height(12.dp))
        GField(accountName, { accountName = it.take(100) }, "Atas nama (sesuai rekening / e-wallet)")
        Spacer(Modifier.height(10.dp))
        GField(account, { account = it.filter { c -> c.isDigit() || c == '+' }.take(30) }, "Nomor rekening / e-wallet", keyboard = KeyboardType.Number)
        Spacer(Modifier.height(10.dp))
        GField(day, { day = it.filter { c -> c.isDigit() }.take(2) }, "Tanggal tiap bulan (1-28)", keyboard = KeyboardType.Number)
        Spacer(Modifier.height(10.dp))
        GField(minAmt, { minAmt = it.filter { c -> c.isDigit() }.take(10) }, "Saldo minimal (Rp)", keyboard = KeyboardType.Number)
        Spacer(Modifier.height(14.dp))
        GButton("Simpan", enabled = !vm.busy && account.length >= 5 && accountName.trim().length >= 2 && method.isNotBlank()) {
            vm.act(
                "autowd_save",
                JSONObject().put("method", method).put("account", account).put("account_name", accountName.trim()).put("day", day.toIntOrNull() ?: 1).put("min_amount", minAmt.toLongOrNull() ?: 0L),
                refresh = listOf("autowd"), successTitle = "Tersimpan",
            )
        }
        if (cfg != null && cfg.optBoolean("is_on")) {
            TextButton(onClick = { vm.act("autowd_off", refresh = listOf("autowd"), successTitle = "Dimatikan") }, modifier = Modifier.fillMaxWidth()) {
                Text("Matikan tarik terjadwal", color = GM.Rose, fontWeight = FontWeight.Bold)
            }
        }
    }
}

/* ---------- Verifikasi email ---------- */

@Composable
fun VerifyScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["verify_status"]
    var code by remember { mutableStateOf("") }
    SubScaffold("Verifikasi Email", onBack) {
        Box(Modifier.rise(0)) { Hero(Icons.Filled.MarkEmailRead, "Verifikasi Email", d?.optString("email") ?: "", GM.TileSky) }
        if (d == null) {
            SkeletonBlock(180.dp)
        } else if (d.optBoolean("verified")) {
            GCard(Modifier.rise(1)) { Notice("Email kamu sudah terverifikasi.", GM.TileGreen) }
        } else {
            GCard(Modifier.rise(1)) {
                if (d.optBoolean("required")) Notice("Owner mewajibkan verifikasi email sebelum menarik saldo.", GM.TileAmber)
                Spacer(Modifier.height(10.dp))
                Text("Kami kirim kode 6 digit ke ${d.optString("email")}. Cek juga folder spam.", color = GM.Ink2, fontSize = 13.sp)
                Spacer(Modifier.height(12.dp))
                GButton("Kirim kode ke email", enabled = !vm.busy) { vm.act("verify_send", successTitle = "Kode dikirim") }
                Spacer(Modifier.height(16.dp))
                GField(code, { code = it.filter { c -> c.isDigit() }.take(6) }, "Kode 6 digit", keyboard = KeyboardType.Number)
                Spacer(Modifier.height(12.dp))
                GButton("Verifikasi", enabled = !vm.busy && code.length == 6, color = GM.Green) {
                    vm.act("verify_check", JSONObject().put("code", code), refresh = listOf("verify_status"), successTitle = "Terverifikasi") { code = "" }
                }
            }
        }
    }
}

/* ---------- Telegram ---------- */

@Composable
fun TelegramScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["telegram"]
    val ctx = LocalContext.current
    val clip = LocalClipboardManager.current
    SubScaffold("Telegram", onBack) {
        Box(Modifier.rise(0)) { Hero(Icons.Filled.Send, "Telegram", "Terima kabar setoran & withdraw langsung di Telegram.", GM.TileIndigo) }
        if (d == null) {
            SkeletonBlock(180.dp)
        } else if (!d.optBoolean("feature_on")) {
            GCard(Modifier.rise(1)) { Notice("Fitur ini belum diaktifkan oleh Owner.", GM.TileAmber) }
        } else if (d.optBoolean("linked")) {
            GCard(Modifier.rise(1)) {
                Notice("Terhubung. Notifikasi dikirim ke Telegram kamu.", GM.TileGreen)
                Spacer(Modifier.height(12.dp))
                OutlinedButton(
                    onClick = { vm.act("tg_unlink", refresh = listOf("telegram"), successTitle = "Terputus") },
                    modifier = Modifier.fillMaxWidth().height(50.dp), shape = RoundedCornerShape(16.dp), border = BorderStroke(1.dp, GM.Rose),
                ) { Text("Putuskan Telegram", color = GM.Rose, fontWeight = FontWeight.Bold) }
            }
        } else {
            GCard(Modifier.rise(1)) {
                Text("Tekan tombol, lalu di Telegram tekan Start.", color = GM.Ink2, fontSize = 13.sp)
                val link = d.str("link")
                if (link != null) {
                    Spacer(Modifier.height(12.dp))
                    GButton("Hubungkan Telegram") {
                        try { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(link)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } catch (e: Exception) { }
                    }
                }
                Spacer(Modifier.height(12.dp))
                Text("Atau kirim manual ke bot:", color = GM.Mute, fontSize = 12.sp)
                Box(Modifier.fillMaxWidth().padding(top = 6.dp).clip(RoundedCornerShape(14.dp)).background(GM.Bg).padding(12.dp)) {
                    Text("/start ${d.optString("code")}", fontFamily = FontFamily.Monospace, color = GM.Ink2, fontSize = 13.sp)
                }
                Row(Modifier.padding(top = 8.dp)) {
                    TextButton(onClick = { clip.setText(AnnotatedString("/start " + d.optString("code"))); Toast.makeText(ctx, "Disalin.", Toast.LENGTH_SHORT).show() }) { Text("Salin") }
                    TextButton(onClick = { vm.act("tg_newcode", refresh = listOf("telegram"), successTitle = "Kode baru dibuat") }) { Text("Buat kode baru") }
                }
            }
        }
    }
}

/* ---------- Notifikasi ---------- */

@Composable
fun NotifScreen(vm: AppViewModel, onBack: () -> Unit) {
    SubScaffold("Notifikasi", onBack) {
        if (vm.unread > 0) {
            TextButton(onClick = { vm.markAllRead() }) { Text("Tandai semua dibaca", color = GM.Brand, fontWeight = FontWeight.Bold) }
        }
        if (vm.notifs.isEmpty()) GCard { EmptyState(Icons.Filled.Notifications, "Belum ada notifikasi.") }
        vm.notifs.forEachIndexed { i, n ->
            GCard(Modifier.rise(i)) {
                Row(verticalAlignment = Alignment.Top) {
                    Tile(Icons.Filled.Notifications, if (n.read) GM.TileSlate else GM.TileBlue, 40.dp)
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(n.title, fontWeight = if (n.read) FontWeight.Medium else FontWeight.ExtraBold, color = GM.Ink)
                        if (n.body.isNotBlank()) Text(n.body, color = GM.Ink2, fontSize = 13.sp)
                        Text(n.time, color = GM.Mute, fontSize = 11.sp)
                    }
                }
            }
        }
    }
}

/* ---------- Saya ---------- */

@Composable
fun ProfileScreen(vm: AppViewModel) {
    val h = vm.home
    val ctx = LocalContext.current
    var confirm by remember { mutableStateOf(false) }
    var showViews by remember { mutableStateOf(false) }
    var showTheme by remember { mutableStateOf(false) }
    val myViews = h?.optJSONObject("user")?.optJSONArray("views").strs()
    val pickAvatar = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri ->
        if (uri != null) vm.upload("staff.php", "avatar", emptyMap(), "avatar", uri, successTitle = "Foto profil diperbarui")
    }
    Column(
        Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 8.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        if (h == null) {
            SkeletonBlock(100.dp)
        } else {
            val u = h.optJSONObject("user")
            val role = u?.optString("role") ?: "member"
            GCard(Modifier.rise(0)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(Modifier.pressable { pickAvatar.launch("image/*") }) {
                        Avatar(u?.optString("name") ?: "", u?.str("avatar_url"), 64.dp)
                        Box(
                            Modifier.align(Alignment.BottomEnd).size(22.dp).clip(CircleShape).background(GM.Card).padding(3.dp)
                                .clip(CircleShape).background(GM.Brand),
                            contentAlignment = Alignment.Center,
                        ) { Icon(Icons.Filled.CameraAlt, "Ganti foto", tint = Color.White, modifier = Modifier.size(12.dp)) }
                    }
                    Spacer(Modifier.width(14.dp))
                    Column {
                        Text(u?.optString("name") ?: "-", fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink)
                        Text(u?.optString("email") ?: "", color = GM.Mute, fontSize = 13.sp)
                        Text(role.replaceFirstChar { it.uppercase() }, color = GM.Brand, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                    }
                }
            }
            if (role != "member") Box(Modifier.rise(1)) { Notice("Akun staf: buka Panel Staf (ikon perisai di atas) untuk ACC setoran, withdraw, live chat, dan kelola.", GM.TileBlue) }
        }
        GCard(Modifier.rise(1)) {
            SectionTitle("Menu")
            Spacer(Modifier.height(12.dp))
            MenuGrid(
                listOf(
                    MenuItem(Icons.Filled.History, GM.TileIndigo, "Riwayat") { vm.selectTab(1) },
                    MenuItem(Icons.Filled.AccountBalanceWallet, GM.TileGreen, "Dompet") { vm.selectTab(3) },
                    MenuItem(Icons.Filled.LocalOffer, GM.TileAmber, "Harga") { vm.open(Route.Harga) },
                    MenuItem(Icons.Filled.MenuBook, GM.TileSky, "Rules") { vm.open(Route.Rules) },
                    MenuItem(Icons.Filled.EmojiEvents, GM.TileRose, "Leaderboard") { vm.open(Route.Leaderboard) },
                    MenuItem(Icons.Filled.Help, GM.TileTeal, "FAQ") { vm.open(Route.Faq) },
                    MenuItem(Icons.Filled.TrackChanges, GM.TileAmber, "Misi") { vm.open(Route.Misi) },
                    MenuItem(Icons.Filled.Group, GM.TileViolet, "Referral") { vm.open(Route.Referral) },
                    MenuItem(Icons.Filled.CalendarMonth, GM.TileGreen, "Tarik Jadwal") { vm.open(Route.AutoWd) },
                    MenuItem(Icons.Filled.MarkEmailRead, GM.TileSky, "Verifikasi") { vm.open(Route.Verify) },
                    MenuItem(Icons.Filled.Send, GM.TileBlue, "Telegram") { vm.open(Route.Telegram) },
                    MenuItem(Icons.Filled.Notifications, GM.TileIndigo, "Notifikasi") { vm.open(Route.Notifs) },
                ) + (if (vm.isStaff) listOf(MenuItem(Icons.Filled.AdminPanelSettings, GM.TileIndigo, "Panel Staf") { vm.open(Route.Staff) })
                else listOf(MenuItem(Icons.Filled.Forum, GM.TileBlue, "Live Chat") { vm.open(Route.MemberChat) }))
                + listOf(MenuItem(Icons.Filled.DarkMode, GM.TileSlate, "Tema") { showTheme = true })
                + (if (myViews.size > 1) listOf(MenuItem(Icons.Filled.SwapHoriz, GM.TileViolet, "Tampilan") { showViews = true }) else emptyList())
            )
        }
        val channel = h?.str("channel_url")
        if (!channel.isNullOrBlank()) {
            OutlinedButton(
                onClick = { try { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(channel)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } catch (e: Exception) { } },
                modifier = Modifier.rise(2).fillMaxWidth().height(52.dp), shape = RoundedCornerShape(16.dp), border = BorderStroke(1.dp, GM.Line),
            ) { Text("Buka Channel", color = GM.Brand, fontWeight = FontWeight.Bold) }
        }
        OutlinedButton(
            onClick = { confirm = true }, modifier = Modifier.rise(3).fillMaxWidth().height(52.dp),
            shape = RoundedCornerShape(16.dp), border = BorderStroke(1.dp, GM.Rose),
        ) {
            Icon(Icons.Filled.ExitToApp, null, tint = GM.Rose)
            Spacer(Modifier.width(8.dp))
            Text("Keluar", color = GM.Rose, fontWeight = FontWeight.Bold)
        }
        Text("Versi ${BuildConfig.VERSION_NAME} (${BuildConfig.VERSION_CODE})", color = GM.Mute, fontSize = 12.sp, modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.Center)
        Spacer(Modifier.height(8.dp))
    }
    if (showViews) ViewSwitchDialog(vm, myViews, h?.optJSONObject("user")?.optString("role").orEmpty()) { showViews = false }
    if (showTheme) ThemeDialog(vm) { showTheme = false }
    if (confirm) {
        AlertDialog(
            onDismissRequest = { confirm = false },
            title = { Text("Keluar dari akun?") },
            text = { Text("Kamu perlu masuk lagi untuk memakai aplikasi.") },
            confirmButton = { TextButton(onClick = { confirm = false; vm.logout() }) { Text("Keluar", color = GM.Rose, fontWeight = FontWeight.Bold) } },
            dismissButton = { TextButton(onClick = { confirm = false }) { Text("Batal") } },
        )
    }
}
