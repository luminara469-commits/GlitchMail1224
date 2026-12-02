package com.glitchmods.glitchmail

import androidx.compose.material.icons.filled.Forum
import androidx.compose.ui.graphics.Brush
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
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.keyframes
import androidx.compose.animation.core.spring
import androidx.compose.ui.graphics.TransformOrigin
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
    // Layar intro tampil minimal ~1,7 detik supaya animasinya sempat terlihat, lalu memudar ke layar tujuan.
    var introDone by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) {
        delay(1700)
        introDone = true
    }
    val shown: Screen? = if (vm.screen is Screen.Loading || !introDone) null else vm.screen
    Box(Modifier.fillMaxSize().background(GM.Bg)) {
        AnimatedContent(
            targetState = shown,
            transitionSpec = {
                (fadeIn(tween(520)) + scaleIn(tween(520, easing = FastOutSlowInEasing), initialScale = 0.94f)) togetherWith
                    (fadeOut(tween(320)) + scaleOut(tween(320), targetScale = 1.05f))
            },
            label = "root",
        ) { s ->
            when (s) {
                null, is Screen.Loading -> IntroSplash()
                is Screen.Offline -> Box(Modifier.fillMaxSize()) {
                    AuroraBackground()
                    InfoScreen(Icons.Filled.CloudOff, GM.TileSlate, "Tidak ada koneksi", s.message, null, "Coba lagi") { vm.start() }
                }
                is Screen.Maintenance -> Box(Modifier.fillMaxSize()) { AuroraBackground(); MaintenanceScreen(s.s) { vm.start() } }
                is Screen.Update -> Box(Modifier.fillMaxSize()) { AuroraBackground(); UpdateScreen(s.s) }
                is Screen.Login -> Box(Modifier.fillMaxSize()) { AuroraBackground(); AuthScreen(vm) }
                is Screen.Main -> MainFrame(vm)
            }
        }
    }
}

/* ---------- Layar status ---------- */

@Composable
fun LoadingScreen() = IntroSplash()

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
        FloatingLogo(72.dp)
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
                Text(it, color = GM.Rose, fontSize = 13.sp, modifier = Modifier.shake(it))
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
                    (slideInHorizontally(tween(380, easing = FastOutSlowInEasing)) { it } + fadeIn(tween(300)) +
                        scaleIn(tween(380, easing = FastOutSlowInEasing), initialScale = 0.96f)) togetherWith
                        (slideOutHorizontally(tween(380, easing = FastOutSlowInEasing)) { -it / 4 } + fadeOut(tween(260)) +
                            scaleOut(tween(380, easing = FastOutSlowInEasing), targetScale = 0.94f))
                } else {
                    (slideInHorizontally(tween(380, easing = FastOutSlowInEasing)) { -it / 4 } + fadeIn(tween(320)) +
                        scaleIn(tween(380, easing = FastOutSlowInEasing), initialScale = 0.94f)) togetherWith
                        (slideOutHorizontally(tween(380, easing = FastOutSlowInEasing)) { it } + fadeOut(tween(220)) +
                            scaleOut(tween(380, easing = FastOutSlowInEasing), targetScale = 0.96f))
                }
            },
            label = "route",
        ) { r ->
            if (r == null) TabsFrame(vm) else RouteScreen(vm, r)
        }
        if (vm.busy) {
            TopProgress(Modifier.statusBarsPadding())
        }
        // Tombol Live Chat melayang untuk member di semua halaman, seperti di website.
        val chatOn = vm.home?.optJSONObject("chat")?.optBoolean("on") == true
        val chatMaint = vm.home?.optJSONObject("chat")?.optBoolean("maint") == true
        if (!vm.isStaff && chatOn && route != Route.MemberChat && route != Route.StorBulk) {
            Box(
                Modifier.align(Alignment.BottomEnd).navigationBarsPadding()
                    .padding(end = 16.dp, bottom = if (route == null) 92.dp else 24.dp)
                    .size(54.dp).shadow(8.dp, CircleShape).clip(CircleShape)
                    .background(if (chatMaint) Brush.linearGradient(listOf(GM.Mute, GM.Mute)) else GM.Grad)
                    .pressable { vm.open(Route.MemberChat) },
                contentAlignment = Alignment.Center,
            ) { Icon(Icons.Filled.Forum, "Live chat", tint = Color.White) }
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
                transitionSpec = {
                    val dir = if (targetState > initialState) 1 else -1
                    (fadeIn(tween(280)) + slideInHorizontally(tween(340, easing = FastOutSlowInEasing)) { it / 8 * dir }) togetherWith
                        (fadeOut(tween(140)) + slideOutHorizontally(tween(340, easing = FastOutSlowInEasing)) { -it / 8 * dir })
                },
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
        val bellT = rememberInfiniteTransition(label = "bell")
        val bellRot by bellT.animateFloat(
            0f, 1f,
            infiniteRepeatable(keyframes { durationMillis = 3200; 0f at 0; 14f at 100; -12f at 220; 10f at 340; -8f at 460; 4f at 560; 0f at 650; 0f at 3200 }),
            label = "bellrot",
        )
        IconButton(onClick = { vm.open(Route.Notifs) }) {
            BadgedBox(badge = { if (vm.unread > 0) Badge { Text(vm.unread.coerceAtMost(99).toString()) } }) {
                Icon(
                    Icons.Filled.Notifications, "Notifikasi", tint = if (vm.unread > 0) GM.Brand else GM.Ink2,
                    modifier = Modifier.graphicsLayer {
                        rotationZ = if (vm.unread > 0) bellRot else 0f
                        transformOrigin = TransformOrigin(0.5f, 0.1f)
                    },
                )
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
    val barW by animateDpAsState(if (selected) 22.dp else 0.dp, spring(dampingRatio = 0.55f, stiffness = 400f), label = "navbar")
    val pillW by animateDpAsState(if (selected) 50.dp else 0.dp, spring(dampingRatio = 0.6f, stiffness = 380f), label = "navpill")
    val sc by animateFloatAsState(if (selected) 1.18f else 1f, spring(dampingRatio = 0.38f, stiffness = 380f), label = "navsc")
    val lift by animateDpAsState(if (selected) (-1).dp else 0.dp, spring(dampingRatio = 0.5f, stiffness = 400f), label = "navlift")
    Column(modifier.fillMaxHeight().pressable(onClick), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
        Box(Modifier.width(barW).height(3.dp).clip(CircleShape).background(GM.Brand))
        Spacer(Modifier.height(4.dp))
        Box(Modifier.height(30.dp), contentAlignment = Alignment.Center) {
            Box(Modifier.width(pillW).height(30.dp).clip(CircleShape).background(GM.Brand.copy(alpha = 0.13f)))
            Icon(
                icon, label, tint = color,
                modifier = Modifier.size(24.dp).offset(y = lift).graphicsLayer { scaleX = sc; scaleY = sc },
            )
        }
        Spacer(Modifier.height(1.dp))
        Text(label, color = color, fontSize = 11.sp, fontWeight = if (selected) FontWeight.Bold else FontWeight.Medium, maxLines = 1)
    }
}

@Composable
private fun StorButton(selected: Boolean, onClick: () -> Unit) {
    val t = rememberInfiniteTransition(label = "storpulse")
    val ring by t.animateFloat(1f, 1.4f, infiniteRepeatable(tween(1500), RepeatMode.Restart), label = "ring")
    val ringAlpha by t.animateFloat(0.35f, 0f, infiniteRepeatable(tween(1500), RepeatMode.Restart), label = "ringa")
    val fly by t.animateFloat(
        0f, 1f,
        infiniteRepeatable(keyframes { durationMillis = 3600; 0f at 0; 0f at 2600; 1f at 2800; -0.4f at 3000; 0f at 3200; 0f at 3600 }),
        label = "storfly",
    )
    val tilt by animateFloatAsState(if (selected) -14f else 0f, spring(dampingRatio = 0.4f, stiffness = 300f), label = "stortilt")
    Box(contentAlignment = Alignment.Center) {
        Box(
            Modifier.size(56.dp).graphicsLayer { scaleX = ring; scaleY = ring; alpha = if (selected) 0f else ringAlpha }
                .clip(CircleShape).background(GM.Brand)
        )
        Box(
            Modifier.size(56.dp).shadow(10.dp, CircleShape).clip(CircleShape).background(GM.Card).padding(3.dp)
                .clip(CircleShape).background(GM.Grad).pressable(onClick),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                Icons.Filled.Send, "Stor Gmail", tint = Color.White,
                modifier = Modifier.graphicsLayer {
                    rotationZ = tilt
                    translationX = fly * 6.dp.toPx()
                    translationY = -fly * 6.dp.toPx()
                },
            )
        }
    }
}
