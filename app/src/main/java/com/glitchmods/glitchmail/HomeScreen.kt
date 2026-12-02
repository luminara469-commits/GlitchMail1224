package com.glitchmods.glitchmail

import android.content.Intent
import android.net.Uri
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
        Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 8.dp),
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
                    Text("Level ${lv.optString("name")}", fontWeight = FontWeight.ExtraBold, color = GM.Brand, fontSize = 16.sp)
                    Text(
                        "$count setoran disetujui" + if (lv.optInt("pct") > 0) " · harga +${lv.optInt("pct")}%" else "",
                        color = GM.Mute, fontSize = 13.sp,
                    )
                    if (nextAt > 0 && !lv.isNull("next_name")) {
                        Spacer(Modifier.height(10.dp))
                        AnimBar(count.toFloat() / nextAt)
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
    items.chunked(perRow).forEach { row ->
        Row(Modifier.fillMaxWidth().padding(bottom = 14.dp)) {
            row.forEach { m ->
                Column(Modifier.weight(1f).pressable(m.onClick), horizontalAlignment = Alignment.CenterHorizontally) {
                    Tile(m.icon, m.tile)
                    Spacer(Modifier.height(6.dp))
                    Text(m.label, fontSize = 11.sp, color = GM.Ink2, textAlign = TextAlign.Center, maxLines = 1)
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

@OptIn(androidx.compose.foundation.ExperimentalFoundationApi::class)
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
            Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(24.dp)).background(GM.Grad).padding(16.dp)) {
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
    Column(
        Modifier.rise(2).fillMaxWidth().clip(RoundedCornerShape(26.dp)).background(GM.Grad)
            .drawBehind {
                drawCircle(Color.White.copy(alpha = 0.10f), radius = 130.dp.toPx(), center = Offset(size.width, 0f))
                drawCircle(Color.White.copy(alpha = 0.08f), radius = 90.dp.toPx(), center = Offset(0f, size.height))
            }
            .padding(16.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("Halo, ${name.ifBlank { "..." }}", color = Color.White, fontWeight = FontWeight.Bold, modifier = Modifier.weight(1f))
            IconButton(onClick = { vm.refreshHome() }) { Icon(Icons.Filled.Refresh, "Muat ulang", tint = Color.White) }
        }
        Text("Saldo tersedia", color = Color.White.copy(alpha = 0.8f), fontSize = 13.sp)
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                if (hide) "Rp ••••••" else rp(shown), color = Color.White, fontSize = 32.sp,
                fontWeight = FontWeight.ExtraBold, modifier = Modifier.weight(1f),
            )
            IconButton(onClick = { hide = !hide }) {
                Icon(if (hide) Icons.Filled.VisibilityOff else Icons.Filled.Visibility, "Sembunyikan saldo", tint = Color.White)
            }
        }
        Spacer(Modifier.height(14.dp))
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
    Column(Modifier.width(72.dp).pressable(onClick), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(50.dp).clip(RoundedCornerShape(17.dp)).background(GM.Card.copy(alpha = 0.2f)), contentAlignment = Alignment.Center) {
            Icon(icon, null, tint = Color.White)
        }
        Spacer(Modifier.height(6.dp))
        Text(label, color = Color.White, fontSize = 11.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
    }
}
