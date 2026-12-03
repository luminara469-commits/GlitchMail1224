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
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.offset
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.ui.graphics.graphicsLayer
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
import androidx.compose.foundation.border
import androidx.compose.ui.draw.drawBehind
import androidx.compose.animation.core.LinearEasing
import androidx.compose.ui.graphics.drawscope.rotate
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
fun MaintenanceScreen(s: ServerState, onRetry: () -> Unit) = MaintenanceFullScreen(s, onRetry)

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
                    .padding(end = 16.dp, bottom = if (route == null) 100.dp else 24.dp)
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
                    (fadeIn(tween(320, delayMillis = 60)) + scaleIn(tween(420, easing = FastOutSlowInEasing), initialScale = 0.94f) +
                        slideInHorizontally(tween(420, easing = FastOutSlowInEasing)) { it / 6 * dir }) togetherWith
                        (fadeOut(tween(150)) + scaleOut(tween(300), targetScale = 0.97f) +
                            slideOutHorizontally(tween(340, easing = FastOutSlowInEasing)) { -it / 8 * dir })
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
    val logoShape = RoundedCornerShape(14.dp)
    Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(
            Modifier.size(42.dp)
                .shadow(8.dp, logoShape, ambientColor = GM.Brand.copy(alpha = 0.5f), spotColor = GM.Brand.copy(alpha = 0.55f))
                .clip(logoShape).background(GM.Grad)
                .border(1.dp, Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.65f), Color.White.copy(alpha = 0.05f))), logoShape),
            contentAlignment = Alignment.Center,
        ) {
            Icon(Icons.Filled.Email, null, tint = Color.White, modifier = Modifier.size(22.dp))
        }
        Spacer(Modifier.width(11.dp))
        Column(Modifier.weight(1f)) {
            Text("Glitch Mail", fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink, maxLines = 1)
            Text(
                if (name.isBlank()) "Selamat datang" else "Halo, $name", fontSize = 11.5.sp, color = Lux.GoldDeep,
                fontWeight = FontWeight.SemiBold, maxLines = 1,
            )
        }
        if (vm.isStaff) {
            IconButton(
                onClick = { vm.open(Route.Staff) },
                modifier = Modifier.size(40.dp).clip(CircleShape).background(GM.Card).border(1.dp, GM.Line, CircleShape),
            ) {
                BadgedBox(badge = { if (vm.staffBadge > 0) Badge { Text(vm.staffBadge.coerceAtMost(99).toString()) } }) {
                    Icon(Icons.Filled.AdminPanelSettings, "Panel staf", tint = GM.Brand)
                }
            }
            Spacer(Modifier.width(8.dp))
        }
        val bellT = rememberInfiniteTransition(label = "bell")
        val bellRot by bellT.animateFloat(
            0f, 1f,
            infiniteRepeatable(keyframes { durationMillis = 3200; 0f at 0; 14f at 100; -12f at 220; 10f at 340; -8f at 460; 4f at 560; 0f at 650; 0f at 3200 }),
            label = "bellrot",
        )
        IconButton(
            onClick = { vm.open(Route.Notifs) },
            modifier = Modifier.size(40.dp).clip(CircleShape).background(GM.Card).border(1.dp, GM.Line, CircleShape),
        ) {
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
        Spacer(Modifier.width(8.dp))
        // Foto profil dengan cincin emas-ungu-biru yang berputar pelan.
        val ringT = rememberInfiniteTransition(label = "avring")
        val ringAng by ringT.animateFloat(0f, 360f, infiniteRepeatable(tween(6000, easing = LinearEasing)), label = "avang")
        val ringColors = listOf(Color(0xFFF6D06F), Color(0xFF9B5CF6), Color(0xFF3B8BFF), Color(0xFFF6D06F))
        Box(
            Modifier.size(46.dp)
                .drawBehind { rotate(ringAng) { drawCircle(Brush.sweepGradient(ringColors), radius = size.minDimension / 2f) } }
                .padding(4.dp)
                .pressable { vm.selectTab(4) },
            contentAlignment = Alignment.Center,
        ) { Avatar(name, avatar, 38.dp) }
    }
}

/** Bar bawah mewah: pil kaca melayang, penanda gradasi yang meluncur, tombol Stor berbingkai emas. */
@Composable
fun BottomBar(tab: Int, onSelect: (Int) -> Unit) {
    val barShape = RoundedCornerShape(30.dp)
    Box(Modifier.fillMaxWidth().navigationBarsPadding().padding(start = 14.dp, end = 14.dp, bottom = 8.dp)) {
        Box(
            Modifier.fillMaxWidth()
                .shadow(18.dp, barShape, ambientColor = GM.Brand.copy(alpha = 0.30f), spotColor = GM.Brand.copy(alpha = 0.40f))
                .clip(barShape).background(GM.Card)
                .border(1.dp, Brush.linearGradient(listOf(GM.Brand.copy(alpha = 0.35f), GM.Line, Lux.Gold.copy(alpha = 0.60f))), barShape)
        ) {
            BoxWithConstraints(Modifier.fillMaxWidth().height(68.dp)) {
                val slot = maxWidth / 5
                // Penanda "cair": meluncur antar tab dengan pegas, sedikit melenting.
                val pos by animateFloatAsState(tab.toFloat(), spring(dampingRatio = 0.55f, stiffness = 260f), label = "navpos")
                val show by animateFloatAsState(if (tab == 2) 0f else 1f, tween(220), label = "navshow")
                Box(
                    Modifier.offset(x = slot * pos + (slot - 54.dp) / 2, y = 10.dp).width(54.dp).height(30.dp)
                        .graphicsLayer { alpha = show }
                        .shadow(8.dp, CircleShape, ambientColor = GM.Brand.copy(alpha = 0.5f), spotColor = GM.Brand.copy(alpha = 0.6f))
                        .clip(CircleShape).background(GM.Grad)
                        .border(1.dp, Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.55f), Color.White.copy(alpha = 0.05f))), CircleShape)
                )
                Row(Modifier.fillMaxSize(), verticalAlignment = Alignment.CenterVertically) {
                    NavItem(Icons.Filled.Home, "Beranda", tab == 0, Modifier.weight(1f)) { onSelect(0) }
                    NavItem(Icons.Filled.History, "Riwayat", tab == 1, Modifier.weight(1f)) { onSelect(1) }
                    Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.BottomCenter) {
                        Text(
                            "Stor", color = if (tab == 2) GM.Brand else GM.Mute, fontSize = 11.sp,
                            fontWeight = if (tab == 2) FontWeight.ExtraBold else FontWeight.Medium, modifier = Modifier.padding(bottom = 9.dp),
                        )
                    }
                    NavItem(Icons.Filled.AccountBalanceWallet, "Dompet", tab == 3, Modifier.weight(1f)) { onSelect(3) }
                    NavItem(Icons.Filled.Person, "Saya", tab == 4, Modifier.weight(1f)) { onSelect(4) }
                }
            }
        }
        Box(Modifier.align(Alignment.TopCenter).offset(y = (-24).dp)) { StorButton(tab == 2) { onSelect(2) } }
    }
}

@Composable
private fun NavItem(icon: ImageVector, label: String, selected: Boolean, modifier: Modifier, onClick: () -> Unit) {
    val iconColor by animateColorAsState(if (selected) Color.White else GM.Mute, label = "navicon")
    val labelColor by animateColorAsState(if (selected) GM.Brand else GM.Mute, label = "navlabel")
    val sc by animateFloatAsState(if (selected) 1.14f else 1f, spring(dampingRatio = 0.38f, stiffness = 380f), label = "navsc")
    Column(modifier.fillMaxHeight().pressable(onClick), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Top) {
        Spacer(Modifier.height(10.dp))
        Box(Modifier.height(30.dp), contentAlignment = Alignment.Center) {
            Icon(
                icon, label, tint = iconColor,
                modifier = Modifier.size(23.dp).graphicsLayer { scaleX = sc; scaleY = sc },
            )
        }
        Spacer(Modifier.height(3.dp))
        Text(label, color = labelColor, fontSize = 11.sp, fontWeight = if (selected) FontWeight.ExtraBold else FontWeight.Medium, maxLines = 1)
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
            Modifier.size(58.dp).graphicsLayer { scaleX = ring; scaleY = ring; alpha = if (selected) 0f else ringAlpha }
                .clip(CircleShape).background(GM.Brand)
        )
        // bingkai emas mengelilingi tombol gradasi
        Box(
            Modifier.size(58.dp)
                .shadow(14.dp, CircleShape, ambientColor = GM.Brand.copy(alpha = 0.5f), spotColor = GM.Brand.copy(alpha = 0.75f))
                .clip(CircleShape).background(Lux.GoldDiag).padding(2.5.dp)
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
