package com.glitchmods.glitchmail

import android.content.Intent
import androidx.compose.foundation.BorderStroke
import androidx.compose.material3.OutlinedButton
import android.content.ContextWrapper
import android.content.Context
import android.app.Activity
import android.net.Uri
import android.widget.Toast
import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedContent
import androidx.compose.material.icons.filled.AdminPanelSettings
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountBalanceWallet
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.CloudOff
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.History
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Send
import androidx.compose.material.icons.filled.SystemUpdate
import androidx.compose.material.icons.filled.Visibility
import androidx.compose.material.icons.filled.VisibilityOff
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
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
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import java.util.Locale

@Composable
fun AppRoot(vm: AppViewModel) {
    Box(Modifier.fillMaxSize().background(GM.Bg)) {
        when (val s = vm.screen) {
            is Screen.Loading -> LoadingScreen()
            is Screen.Offline -> InfoScreen(Icons.Filled.CloudOff, GM.TileSlate, "Tidak ada koneksi", s.message, null, "Coba lagi") { vm.start() }
            is Screen.Maintenance -> MaintenanceScreen(s.s) { vm.start() }
            is Screen.Update -> UpdateScreen(s.s)
            is Screen.Login -> AuthScreen(vm)
            is Screen.Main -> MainFrame(vm)
        }
    }
}

/* ---------- Layar status ---------- */

@Composable
fun LoadingScreen() {
    val t = rememberInfiniteTransition(label = "load")
    val s by t.animateFloat(0.92f, 1.08f, infiniteRepeatable(tween(900), RepeatMode.Reverse), label = "loadscale")
    Box(Modifier.fillMaxSize().background(GM.Grad), contentAlignment = Alignment.Center) {
        Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.graphicsLayer { scaleX = s; scaleY = s }) {
            Icon(Icons.Filled.Email, null, tint = Color.White, modifier = Modifier.size(52.dp))
            Spacer(Modifier.height(10.dp))
            Text("Glitch Mail", color = Color.White, fontSize = 28.sp, fontWeight = FontWeight.ExtraBold)
        }
    }
}

@Composable
fun InfoScreen(
    icon: ImageVector, tile: Pair<Color, Color>, title: String, message: String,
    countdown: String?, actionLabel: String?, onAction: () -> Unit,
) {
    Column(
        Modifier.fillMaxSize().systemBarsPadding().padding(24.dp),
        verticalArrangement = Arrangement.Center, horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        GCard(Modifier.rise()) {
            Column(Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
                Tile(icon, tile, 64.dp)
                Spacer(Modifier.height(16.dp))
                Text(title, fontSize = 20.sp, fontWeight = FontWeight.ExtraBold, color = GM.Ink, textAlign = TextAlign.Center)
                Spacer(Modifier.height(8.dp))
                Text(message, color = GM.Ink2, textAlign = TextAlign.Center)
                if (countdown != null) {
                    Spacer(Modifier.height(16.dp))
                    Text("Perkiraan selesai", color = GM.Mute, fontSize = 12.sp)
                    Text(countdown, fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, color = GM.Brand)
                }
                if (actionLabel != null) {
                    Spacer(Modifier.height(20.dp))
                    GButton(actionLabel, onClick = onAction)
                }
            }
        }
    }
}

@Composable
fun MaintenanceScreen(s: ServerState, onRetry: () -> Unit) {
    var tick by remember { mutableStateOf(0) }
    LaunchedEffect(s) {
        while (true) {
            delay(1000)
            tick++
        }
    }
    val rem = remember(tick, s) { if (s.countdown) s.remainingSec() else null }
    val text = rem?.let {
        String.format(Locale.US, "%02d:%02d:%02d", it / 3600, (it % 3600) / 60, it % 60)
    }
    InfoScreen(Icons.Filled.Build, GM.TileRose, s.title.ifBlank { "Aplikasi sedang maintenance" }, s.message, text, "Cek lagi", onRetry)
}

@Composable
fun UpdateScreen(s: ServerState) {
    val ctx = LocalContext.current
    InfoScreen(
        Icons.Filled.SystemUpdate, GM.TileBlue, "Pembaruan diperlukan",
        s.updateMsg.ifBlank { "Versi baru aplikasi tersedia. Perbarui untuk melanjutkan." }, null,
        if (s.updateUrl.isNotBlank()) "Perbarui sekarang" else null,
    ) {
        try {
            ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(s.updateUrl)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        } catch (e: Exception) {
            Toast.makeText(ctx, "Tidak bisa membuka link.", Toast.LENGTH_SHORT).show()
        }
    }
}

/* ---------- Login ---------- */

@Composable
fun LoginScreen(vm: AppViewModel) {
    val ctx = LocalContext.current
    var email by rememberSaveable { mutableStateOf("") }
    var pass by rememberSaveable { mutableStateOf("") }
    var code by rememberSaveable { mutableStateOf("") }
    var show by remember { mutableStateOf(false) }
    var host: Context = ctx
    while (host is ContextWrapper && host !is Activity) host = host.baseContext
    val activity = host as? Activity

    Column(
        Modifier.fillMaxSize().systemBarsPadding().verticalScroll(rememberScrollState()).padding(24.dp),
        verticalArrangement = Arrangement.Center, horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Box(Modifier.rise(0).size(72.dp).clip(RoundedCornerShape(24.dp)).background(GM.Grad), contentAlignment = Alignment.Center) {
            Icon(Icons.Filled.Email, null, tint = Color.White, modifier = Modifier.size(34.dp))
        }
        Spacer(Modifier.height(16.dp))
        Text("Selamat datang kembali", fontSize = 22.sp, fontWeight = FontWeight.ExtraBold, color = GM.Ink, modifier = Modifier.rise(1))
        Text("Masuk ke panel untuk melanjutkan.", color = GM.Mute, modifier = Modifier.rise(1))
        Spacer(Modifier.height(24.dp))
        GCard(Modifier.rise(2)) {
            val googleStep = vm.pendingGoogle != null
            if (googleStep) {
                Notice("Akun staf ini memakai verifikasi 2 langkah. Masukkan kode 6 digit dari aplikasi authenticator.", GM.TileBlue)
            } else {
                GField(email, { email = it }, "Email panel", icon = Icons.Filled.Email, keyboard = KeyboardType.Email)
                Spacer(Modifier.height(12.dp))
                GField(
                    pass, { pass = it }, "Password panel", icon = Icons.Filled.Lock, keyboard = KeyboardType.Password,
                    trailing = {
                        IconButton(onClick = { show = !show }) {
                            Icon(if (show) Icons.Filled.VisibilityOff else Icons.Filled.Visibility, "Tampilkan password")
                        }
                    },
                    visual = if (show) VisualTransformation.None else PasswordVisualTransformation(),
                )
            }
            if (!googleStep) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    TextButton(onClick = { vm.setAuthMode(AuthMode.ForgotEmail) }) { Text("Lupa password?") }
                }
            }
            if (vm.need2fa) {
                Spacer(Modifier.height(12.dp))
                GField(code, { code = it.filter { c -> c.isDigit() }.take(6) }, "Kode 2FA (6 digit)", keyboard = KeyboardType.Number)
            }
            vm.authInfo?.let {
                Spacer(Modifier.height(12.dp))
                Notice(it, GM.TileGreen)
            }
            vm.loginError?.let {
                Spacer(Modifier.height(12.dp))
                Text(it, color = GM.Rose, fontSize = 13.sp)
            }
            Spacer(Modifier.height(16.dp))
            val canGo = if (googleStep) code.length == 6 else email.isNotBlank() && pass.isNotEmpty()
            GButton(if (vm.loginBusy) "Memproses..." else "Masuk", enabled = !vm.loginBusy && canGo) {
                if (googleStep) vm.googleSubmit2fa(code) else vm.login(email, pass, code)
            }
            if (vm.googleClientId != null && !googleStep) {
                Spacer(Modifier.height(14.dp))
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(Modifier.weight(1f).height(1.dp).background(GM.Line))
                    Text("  atau  ", color = GM.Mute, fontSize = 12.sp)
                    Box(Modifier.weight(1f).height(1.dp).background(GM.Line))
                }
                Spacer(Modifier.height(14.dp))
                OutlinedButton(
                    onClick = { activity?.let { vm.loginWithGoogle(it) } }, enabled = !vm.loginBusy,
                    modifier = Modifier.fillMaxWidth().height(52.dp), shape = RoundedCornerShape(16.dp), border = BorderStroke(1.dp, GM.Line),
                ) {
                    Box(Modifier.size(24.dp).clip(CircleShape).background(GM.Card), contentAlignment = Alignment.Center) {
                        Text("G", color = Color(0xFF4285F4), fontWeight = FontWeight.ExtraBold, fontSize = 16.sp)
                    }
                    Spacer(Modifier.width(10.dp))
                    Text("Masuk dengan Google", color = GM.Ink, fontWeight = FontWeight.Bold)
                }
            }
        }
        Spacer(Modifier.height(12.dp))
        TextButton(onClick = { vm.setAuthMode(AuthMode.Register) }) { Text("Belum punya akun? Daftar") }
    }
}

/* ---------- Bingkai utama: tab + halaman dalam ---------- */

@Composable
fun MainFrame(vm: AppViewModel) {
    BackHandler(enabled = vm.stack.isNotEmpty() || vm.tab != 0) {
        if (!vm.back()) vm.selectTab(0)
    }
    val route = vm.stack.lastOrNull()
    if (vm.welcomeVisible) WelcomeDialog(vm)
    Box(Modifier.fillMaxSize()) {
        AnimatedContent(
            targetState = route,
            transitionSpec = {
                if (targetState != null) {
                    (slideInHorizontally(tween(320)) { it } + fadeIn(tween(320))) togetherWith
                        (slideOutHorizontally(tween(320)) { -it / 5 } + fadeOut(tween(200)))
                } else {
                    (slideInHorizontally(tween(320)) { -it / 5 } + fadeIn(tween(320))) togetherWith
                        (slideOutHorizontally(tween(320)) { it } + fadeOut(tween(200)))
                }
            },
            label = "route",
        ) { r ->
            if (r == null) TabsFrame(vm) else RouteScreen(vm, r)
        }
        if (vm.busy) {
            LinearProgressIndicator(Modifier.fillMaxWidth().statusBarsPadding(), color = GM.Brand, trackColor = Color.Transparent)
        }
        vm.dialog?.let { ResultDialog(it) { vm.dismissDialog() } }
    }
}

@Composable
fun RouteScreen(vm: AppViewModel, r: Route) {
    val back = { vm.back(); Unit }
    when (r) {
        Route.Notifs -> NotifScreen(vm, back)
        Route.Harga -> HargaScreen(vm, back)
        Route.Rules -> RulesScreen(vm, back)
        Route.Leaderboard -> LeaderboardScreen(vm, back)
        Route.Faq -> FaqScreen(vm, back)
        Route.Misi -> MisiScreen(vm, back)
        Route.Telegram -> TelegramScreen(vm, back)
        Route.AutoWd -> AutoWdScreen(vm, back)
        Route.Verify -> VerifyScreen(vm, back)
        Route.Referral -> ReferralScreen(vm, back)
        Route.StorBulk -> StorBulkScreen(vm, back)
        Route.MemberChat -> MemberChatScreen(vm, back)
        Route.Staff -> StaffHubScreen(vm, back)
        Route.StaffReview -> StaffReviewScreen(vm, back)
        Route.StaffWd -> StaffWdScreen(vm, back)
        Route.StaffChat -> StaffInboxScreen(vm, back)
        Route.StaffChatRoom -> StaffRoomScreen(vm, back)
        Route.StaffAppeals -> StaffAppealsScreen(vm, back)
        Route.StaffUsers -> StaffUsersScreen(vm, back)
        Route.StaffAnn -> StaffAnnScreen(vm, back)
        Route.StaffBlacklist -> StaffBlacklistScreen(vm, back)
        Route.StaffAudit -> StaffAuditScreen(vm, back)
        Route.StaffStats -> StaffStatsScreen(vm, back)
        Route.Panel -> PanelScreen(vm, back)
    }
}

@Composable
fun TabsFrame(vm: AppViewModel) {
    Scaffold(
        containerColor = GM.Bg,
        bottomBar = { BottomBar(vm.tab) { vm.selectTab(it) } },
    ) { pad ->
        Column(Modifier.padding(pad).fillMaxSize()) {
            TopBar(vm)
            AnimatedContent(
                targetState = vm.tab,
                transitionSpec = { fadeIn(tween(240)) togetherWith fadeOut(tween(120)) },
                label = "tabs", modifier = Modifier.weight(1f),
            ) { t ->
                when (t) {
                    0 -> HomeScreen(vm)
                    1 -> HistoryScreen(vm)
                    2 -> StorScreen(vm)
                    3 -> WalletScreen(vm)
                    else -> ProfileScreen(vm)
                }
            }
        }
    }
}

@Composable
fun TopBar(vm: AppViewModel) {
    val name = vm.home?.optJSONObject("user")?.optString("name") ?: ""
    val avatar = vm.home?.optJSONObject("user")?.str("avatar_url")
    Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(38.dp).clip(RoundedCornerShape(13.dp)).background(GM.Grad), contentAlignment = Alignment.Center) {
            Icon(Icons.Filled.Email, null, tint = Color.White, modifier = Modifier.size(20.dp))
        }
        Spacer(Modifier.width(10.dp))
        Text("Glitch Mail", fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink, modifier = Modifier.weight(1f))
        if (vm.isStaff) {
            IconButton(onClick = { vm.open(Route.Staff) }) {
                BadgedBox(badge = { if (vm.staffBadge > 0) Badge { Text(vm.staffBadge.coerceAtMost(99).toString()) } }) {
                    Icon(Icons.Filled.AdminPanelSettings, "Panel staf", tint = GM.Brand)
                }
            }
        }
        IconButton(onClick = { vm.open(Route.Notifs) }) {
            BadgedBox(badge = { if (vm.unread > 0) Badge { Text(vm.unread.coerceAtMost(99).toString()) } }) {
                Icon(Icons.Filled.Notifications, "Notifikasi", tint = GM.Ink2)
            }
        }
        Spacer(Modifier.width(4.dp))
        Box(Modifier.pressable { vm.selectTab(4) }) { Avatar(name, avatar, 38.dp) }
    }
}

/** Bar bawah: tombol Stor melayang di tengah, label tidak terpotong, aman terhadap tombol navigasi sistem. */
@Composable
fun BottomBar(tab: Int, onSelect: (Int) -> Unit) {
    Box(Modifier.fillMaxWidth()) {
        Column(Modifier.fillMaxWidth().shadow(14.dp).background(GM.Card).navigationBarsPadding()) {
            Row(Modifier.fillMaxWidth().height(68.dp), verticalAlignment = Alignment.CenterVertically) {
                NavItem(Icons.Filled.Home, "Beranda", tab == 0, Modifier.weight(1f)) { onSelect(0) }
                NavItem(Icons.Filled.History, "Riwayat", tab == 1, Modifier.weight(1f)) { onSelect(1) }
                Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.BottomCenter) {
                    Text(
                        "Stor", color = if (tab == 2) GM.Brand else GM.Mute, fontSize = 11.sp,
                        fontWeight = if (tab == 2) FontWeight.Bold else FontWeight.Medium, modifier = Modifier.padding(bottom = 9.dp),
                    )
                }
                NavItem(Icons.Filled.AccountBalanceWallet, "Dompet", tab == 3, Modifier.weight(1f)) { onSelect(3) }
                NavItem(Icons.Filled.Person, "Saya", tab == 4, Modifier.weight(1f)) { onSelect(4) }
            }
        }
        Box(Modifier.align(Alignment.TopCenter).offset(y = (-24).dp)) { StorButton(tab == 2) { onSelect(2) } }
    }
}

@Composable
private fun NavItem(icon: ImageVector, label: String, selected: Boolean, modifier: Modifier, onClick: () -> Unit) {
    val color by animateColorAsState(if (selected) GM.Brand else GM.Mute, label = "navcolor")
    val barW by animateDpAsState(if (selected) 22.dp else 0.dp, label = "navbar")
    Column(modifier.fillMaxHeight().pressable(onClick), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
        Box(Modifier.width(barW).height(3.dp).clip(CircleShape).background(GM.Brand))
        Spacer(Modifier.height(6.dp))
        Icon(icon, label, tint = color, modifier = Modifier.size(24.dp))
        Spacer(Modifier.height(2.dp))
        Text(label, color = color, fontSize = 11.sp, fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium, maxLines = 1)
    }
}

@Composable
private fun StorButton(selected: Boolean, onClick: () -> Unit) {
    val t = rememberInfiniteTransition(label = "storpulse")
    val ring by t.animateFloat(1f, 1.4f, infiniteRepeatable(tween(1500), RepeatMode.Restart), label = "ring")
    val ringAlpha by t.animateFloat(0.35f, 0f, infiniteRepeatable(tween(1500), RepeatMode.Restart), label = "ringa")
    Box(contentAlignment = Alignment.Center) {
        Box(
            Modifier.size(56.dp).graphicsLayer { scaleX = ring; scaleY = ring; alpha = if (selected) 0f else ringAlpha }
                .clip(CircleShape).background(GM.Brand)
        )
        Box(
            Modifier.size(56.dp).shadow(10.dp, CircleShape).clip(CircleShape).background(GM.Card).padding(3.dp)
                .clip(CircleShape).background(GM.Grad).pressable(onClick),
            contentAlignment = Alignment.Center,
        ) { Icon(Icons.Filled.Send, "Stor Gmail", tint = Color.White) }
    }
}
