package com.glitchmods.glitchmail

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.core.animateFloat
import androidx.compose.foundation.border
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.material.icons.filled.Star
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.style.TextOverflow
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
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountBalanceWallet
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.CalendarMonth
import androidx.compose.material.icons.filled.Campaign
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.Forum
import androidx.compose.material.icons.filled.Group
import androidx.compose.material.icons.filled.Help
import androidx.compose.material.icons.filled.History
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.LocalOffer
import androidx.compose.material.icons.filled.MenuBook
import androidx.compose.material.icons.filled.Payments
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Send
import androidx.compose.material.icons.filled.TrackChanges
import androidx.compose.material.icons.filled.Visibility
import androidx.compose.material.icons.filled.VisibilityOff
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material.icons.filled.Whatshot
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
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
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import org.json.JSONObject

@Composable
fun HomeScreen(vm: AppViewModel) {
    val h = vm.home
    Column(
        Modifier.fillMaxSize().luxAmbient().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 8.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        if (h == null) {
            SkeletonBlock(170.dp)
            SkeletonBlock(90.dp)
            SkeletonBlock(160.dp)
        } else {
            h.str("emergency")?.let { Box(Modifier.rise(0)) { Notice(it, GM.TileRose, Icons.Filled.Warning) } }
            h.optJSONObject("maintenance")?.let {
                Box(Modifier.rise(0)) { Notice(it.optString("title") + ". " + it.optString("message"), GM.TileAmber, Icons.Filled.Build) }
            }
            Banners(h.optJSONArray("announcements").objs())
            BalanceCard(vm, h)
            if (vm.isStaff) StaffCard(vm)

            h.optJSONObject("promo")?.let { pr ->
                GCard(Modifier.rise(2)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Tile(Icons.Filled.Whatshot, GM.TileAmber)
                        Spacer(Modifier.width(12.dp))
                        Column {
                            Text(pr.optString("title"), fontWeight = FontWeight.Bold, color = GM.Ink)
                            Text("Harga setoran +${pr.optInt("pct")}% · berakhir ${pr.optString("ends_at")}", color = GM.Mute, fontSize = 12.sp)
                        }
                    }
                }
            }

            h.optJSONObject("level")?.let { lv ->
                GCard(Modifier.rise(3)) {
                    val count = lv.optInt("count")
                    val nextAt = if (lv.isNull("next_at")) 0 else lv.optInt("next_at")
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Box(
                            Modifier.size(26.dp).clip(CircleShape).background(Lux.GoldDiag).border(1.dp, Color.White.copy(alpha = 0.6f), CircleShape),
                            contentAlignment = Alignment.Center,
                        ) { Icon(Icons.Filled.Star, null, tint = Color.White, modifier = Modifier.size(15.dp)) }
                        Spacer(Modifier.width(9.dp))
                        Text("Level ${lv.optString("name")}", fontWeight = FontWeight.ExtraBold, color = Lux.GoldDeep, fontSize = 17.sp)
                    }
                    Spacer(Modifier.height(4.dp))
                    Text(
                        "$count setoran disetujui" + if (lv.optInt("pct") > 0) " · harga +${lv.optInt("pct")}%" else "",
                        color = GM.Mute, fontSize = 13.sp,
                    )
                    if (nextAt > 0 && !lv.isNull("next_name")) {
                        Spacer(Modifier.height(10.dp))
                        AnimBar(count.toFloat() / nextAt, brush = Lux.GoldBrush)
                        Spacer(Modifier.height(6.dp))
                        Text("${(nextAt - count).coerceAtLeast(0)} setoran lagi menuju ${lv.optString("next_name")}", color = GM.Mute, fontSize = 12.sp)
                    }
                }
            }

            h.optJSONObject("referral")?.let { rf ->
                GCard(Modifier.rise(4)) {
                    Text("Saldo referral", color = GM.Mute, fontSize = 12.sp)
                    Text(rp(countUp(rf.optLong("balance"))), fontSize = 26.sp, fontWeight = FontWeight.ExtraBold, color = GM.Ink)
                    Text("${rf.optInt("paid")} dari ${rf.optInt("friends")} teman sudah bonus", color = GM.Mute, fontSize = 13.sp)
                    Spacer(Modifier.height(12.dp))
                    GButton("Lihat Referral", color = GM.TileViolet.second) { vm.open(Route.Referral) }
                }
            }

            GCard(Modifier.rise(4)) {
                SectionTitle("Menu cepat")
                Spacer(Modifier.height(12.dp))
                val items = listOf(
                    MenuItem(Icons.Filled.Send, GM.TileBlue, "Stor Gmail") { vm.selectTab(2) },
                    MenuItem(Icons.Filled.LocalOffer, GM.TileAmber, "Harga") { vm.open(Route.Harga) },
                    MenuItem(Icons.Filled.MenuBook, GM.TileSky, "Rules") { vm.open(Route.Rules) },
                    MenuItem(Icons.Filled.Group, GM.TileViolet, "Referral") { vm.open(Route.Referral) },
                    MenuItem(Icons.Filled.EmojiEvents, GM.TileRose, "Leaderboard") { vm.open(Route.Leaderboard) },
                    MenuItem(Icons.Filled.Help, GM.TileTeal, "FAQ") { vm.open(Route.Faq) },
                    MenuItem(Icons.Filled.TrackChanges, GM.TileAmber, "Misi") { vm.open(Route.Misi) },
                    MenuItem(Icons.Filled.CalendarMonth, GM.TileGreen, "Tarik Jadwal") { vm.open(Route.AutoWd) },
                ) + (if (vm.isStaff) emptyList() else listOf(MenuItem(Icons.Filled.Forum, GM.TileBlue, "Live Chat") { vm.open(Route.MemberChat) }))
                MenuGrid(items)
            }

            GCard(Modifier.rise(5)) {
                InfoRow(Icons.Filled.Info, GM.TileBlue, "Proses penarikan: ${h.optString("withdraw_note")}")
                Spacer(Modifier.height(12.dp))
                InfoRow(Icons.Filled.LocalOffer, GM.TileGreen, "Harga ${rp(h.optLong("price"))} per akun, berapa pun jumlah setoranmu.")
                Spacer(Modifier.height(12.dp))
                InfoRow(Icons.Filled.AccountBalanceWallet, GM.TileViolet, "Minimal penarikan ${rp(h.optLong("min_withdraw"))}.")
            }
        }
        Spacer(Modifier.height(8.dp))
    }
}

class MenuItem(val icon: ImageVector, val tile: Pair<Color, Color>, val label: String, val onClick: () -> Unit)

@Composable
fun MenuGrid(items: List<MenuItem>, perRow: Int = 4) {
    var idx = 0
    items.chunked(perRow).forEach { row ->
        Row(Modifier.fillMaxWidth().padding(bottom = 18.dp)) {
            row.forEach { m ->
                val i = idx++
                Column(Modifier.weight(1f).cascade(i).luxPress(m.onClick), horizontalAlignment = Alignment.CenterHorizontally) {
                    Tile(m.icon, m.tile, 56.dp)
                    Spacer(Modifier.height(8.dp))
                    Text(m.label, fontSize = 11.5.sp, fontWeight = FontWeight.Bold, color = GM.Ink2, textAlign = TextAlign.Center, maxLines = 1, overflow = TextOverflow.Ellipsis)
                }
            }
            repeat(perRow - row.size) { Spacer(Modifier.weight(1f)) }
        }
    }
}

@Composable
fun InfoRow(icon: ImageVector, c: Pair<Color, Color>, text: String) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Tile(icon, c, 40.dp)
        Spacer(Modifier.width(12.dp))
        Text(text, color = GM.Ink2, fontSize = 13.sp, modifier = Modifier.weight(1f))
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun Banners(items: List<JSONObject>) {
    if (items.isEmpty()) return
    val ctx = LocalContext.current
    val pager = rememberPagerState(pageCount = { items.size })
    LaunchedEffect(items.size) {
        if (items.size > 1) {
            while (true) {
                delay(5000)
                pager.animateScrollToPage((pager.currentPage + 1) % items.size)
            }
        }
    }
    Column(Modifier.rise(1)) {
        HorizontalPager(state = pager, pageSpacing = 12.dp) { page ->
            val x = items[page]
            Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(24.dp)).background(GM.Grad).auroraSheen().border(1.dp, Brush.linearGradient(listOf(Lux.Gold.copy(alpha = 0.8f), Color.White.copy(alpha = 0.10f), Lux.Gold.copy(alpha = 0.5f))), RoundedCornerShape(24.dp)).padding(16.dp)) {
                Row(verticalAlignment = Alignment.Top) {
                    Box(Modifier.size(40.dp).clip(RoundedCornerShape(14.dp)).background(GM.Card.copy(alpha = 0.2f)), contentAlignment = Alignment.Center) {
                        Icon(Icons.Filled.Campaign, null, tint = Color.White)
                    }
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text(x.optString("title"), color = Color.White, fontWeight = FontWeight.ExtraBold)
                        Text(x.optString("message"), color = Color.White.copy(alpha = 0.9f), fontSize = 13.sp)
                    }
                }
                val url = x.optString("button_url")
                val label = x.optString("button_text")
                if (url.isNotBlank() && label.isNotBlank()) {
                    Spacer(Modifier.height(12.dp))
                    Box(
                        Modifier.clip(RoundedCornerShape(14.dp)).background(GM.Card).pressable {
                            try { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } catch (e: Exception) { }
                        }.padding(horizontal = 16.dp, vertical = 10.dp)
                    ) { Text(label, color = GM.Brand, fontWeight = FontWeight.Bold, fontSize = 13.sp) }
                }
            }
        }
        if (items.size > 1) {
            Spacer(Modifier.height(8.dp))
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.Center) {
                repeat(items.size) { i ->
                    Box(
                        Modifier.padding(horizontal = 3.dp).size(if (i == pager.currentPage) 18.dp else 7.dp, 7.dp)
                            .clip(CircleShape).background(if (i == pager.currentPage) GM.Brand else GM.Line)
                    )
                }
            }
        }
    }
}

@Composable
private fun BalanceCard(vm: AppViewModel, h: JSONObject) {
    var hide by rememberSaveable { mutableStateOf(false) }
    val shown = countUp(h.optLong("balance"))
    val name = h.optJSONObject("user")?.optString("name") ?: ""
    val shape = RoundedCornerShape(28.dp)
    val tr = rememberInfiniteTransition(label = "bcsweep")
    val bp by tr.animateFloat(0f, 1f, infiniteRepeatable(tween(5200, easing = LinearEasing)), label = "bcp")
    Column(
        Modifier.rise(2).fillMaxWidth()
            .shadow(20.dp, shape, ambientColor = Color(0xFF1B3BB8).copy(alpha = 0.55f), spotColor = Color(0xFF3B2FD0).copy(alpha = 0.65f))
            .clip(shape)
            .background(Brush.linearGradient(Lux.Night, start = Offset.Zero, end = Offset(900f, 1100f)))
            .auroraSheen(a = Color(0xFF7FB2FF).copy(alpha = 0.22f), b = Color(0xFFB794F6).copy(alpha = 0.30f))
            .drawBehind {
                val c = Offset(size.width * 0.92f, size.height * 0.16f)
                for (i in 1..4) {
                    drawCircle(Color.White.copy(alpha = 0.07f), radius = 46.dp.toPx() * i, center = c, style = Stroke(1.dp.toPx()))
                }
                val x = (-0.4f + bp * 1.8f) * size.width
                drawRect(
                    Brush.linearGradient(
                        listOf(Color.Transparent, Color(0xFFF6D06F).copy(alpha = 0.16f), Color.Transparent),
                        start = Offset(x, 0f), end = Offset(x + size.width * 0.3f, size.height),
                    )
                )
            }
            .border(
                1.dp,
                Brush.linearGradient(listOf(Color(0xFFF6D06F).copy(alpha = 0.85f), Color.White.copy(alpha = 0.08f), Color(0xFFF6D06F).copy(alpha = 0.55f))),
                shape,
            )
            .padding(18.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            // chip emas ala kartu premium
            Box(
                Modifier.size(34.dp, 26.dp).clip(RoundedCornerShape(7.dp)).background(Lux.GoldDiag)
                    .border(1.dp, Color.White.copy(alpha = 0.5f), RoundedCornerShape(7.dp))
                    .drawBehind {
                        val c = Color(0xFF8A5A00).copy(alpha = 0.45f)
                        val st = 1.dp.toPx()
                        drawLine(c, Offset(0f, size.height / 2f), Offset(size.width, size.height / 2f), st)
                        drawLine(c, Offset(size.width / 3f, 0f), Offset(size.width / 3f, size.height), st)
                        drawLine(c, Offset(size.width * 2f / 3f, 0f), Offset(size.width * 2f / 3f, size.height), st)
                    },
            )
            Spacer(Modifier.width(10.dp))
            Text(
                "GLITCH MAIL", color = Color(0xFFF6D06F), fontSize = 11.sp, fontWeight = FontWeight.ExtraBold,
                letterSpacing = 2.sp, modifier = Modifier.weight(1f),
            )
            GlassIconButton(Icons.Filled.Refresh, "Muat ulang") { vm.refreshHome() }
            Spacer(Modifier.width(8.dp))
            GlassIconButton(if (hide) Icons.Filled.VisibilityOff else Icons.Filled.Visibility, "Sembunyikan saldo") { hide = !hide }
        }
        Spacer(Modifier.height(16.dp))
        Text("SALDO TERSEDIA", color = Color.White.copy(alpha = 0.70f), fontSize = 11.sp, fontWeight = FontWeight.SemiBold, letterSpacing = 1.6.sp)
        Spacer(Modifier.height(2.dp))
        Text(
            if (hide) "Rp \u2022\u2022\u2022\u2022\u2022\u2022" else rp(shown), color = Color.White, fontSize = 34.sp,
            fontWeight = FontWeight.ExtraBold, maxLines = 1,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            name.ifBlank { "..." }.uppercase(), color = Color(0xFFF6D06F).copy(alpha = 0.95f), fontSize = 12.sp,
            fontWeight = FontWeight.Bold, letterSpacing = 1.6.sp, maxLines = 1, overflow = TextOverflow.Ellipsis,
        )
        Spacer(Modifier.height(18.dp))
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            QuickAction(Icons.Filled.Send, "Stor Gmail") { vm.selectTab(2) }
            QuickAction(Icons.Filled.Payments, "Tarik Saldo") { vm.selectTab(3) }
            QuickAction(Icons.Filled.History, "Riwayat") { vm.selectTab(1) }
            QuickAction(Icons.Filled.Group, "Referral") { vm.open(Route.Referral) }
        }
    }
}

@Composable
private fun QuickAction(icon: ImageVector, label: String, onClick: () -> Unit) {
    val qs = RoundedCornerShape(18.dp)
    Column(Modifier.width(72.dp).luxPress(onClick), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(
            Modifier.size(54.dp).clip(qs)
                .background(Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.24f), Color.White.copy(alpha = 0.08f))))
                .border(1.dp, Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.60f), Color.White.copy(alpha = 0.08f))), qs)
                .shineOnce(700L, 1000),
            contentAlignment = Alignment.Center,
        ) {
            Icon(icon, null, tint = Color.White, modifier = Modifier.size(25.dp))
        }
        Spacer(Modifier.height(7.dp))
        Text(label, color = Color.White, fontSize = 11.sp, fontWeight = FontWeight.Bold, maxLines = 1)
    }
}
