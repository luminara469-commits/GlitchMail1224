package com.glitchmods.glitchmail

import androidx.compose.ui.graphics.asImageBitmap
import android.content.Intent
import android.widget.Toast
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CardGiftcard
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Group
import androidx.compose.material.icons.filled.Help
import androidx.compose.material.icons.filled.LocalOffer
import androidx.compose.material.icons.filled.MenuBook
import androidx.compose.material.icons.filled.Send
import androidx.compose.material3.Icon
import androidx.compose.material3.OutlinedButton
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
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.material.icons.filled.AccountBalanceWallet
import androidx.compose.material.icons.filled.Block
import androidx.compose.material.icons.filled.Campaign
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.Headset
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Payments
import androidx.compose.material.icons.filled.Schedule
import androidx.compose.material.icons.filled.Shield
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.Warning
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.withStyle
import org.json.JSONObject

/* ---------- Referral ---------- */

@Composable
fun ReferralScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["referral"]
    val ctx = LocalContext.current
    val clip = LocalClipboardManager.current
    SubScaffold("Referral", onBack) {
        if (d == null) {
            SkeletonBlock(200.dp)
            SkeletonBlock(150.dp)
        } else {
            val pct = d.optInt("percent")
            Column(
                Modifier.rise(0).fillMaxWidth().clip(RoundedCornerShape(26.dp))
                    .background(Brush.linearGradient(listOf(Color(0xFF3A63E8), Color(0xFF8B5CF6)))).padding(20.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Icon(Icons.Filled.CardGiftcard, null, tint = Color.White, modifier = Modifier.size(44.dp))
                Spacer(Modifier.height(8.dp))
                Text("PROGRAM REFERRAL REWARD", color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, textAlign = TextAlign.Center)
                Text("Dapatkan $pct% bonus dari setoran pertama teman!", color = Color.White.copy(alpha = 0.9f), textAlign = TextAlign.Center, fontSize = 13.sp)
            }
            GCard(Modifier.rise(1)) {
                StepRow("1", "Bagikan link", "Undang teman lewat link referral kamu.")
                Spacer(Modifier.height(10.dp))
                StepRow("2", "Teman stor Gmail", "Teman daftar dan mengirim stor Gmail pertamanya.")
                Spacer(Modifier.height(10.dp))
                StepRow("3", "Bonus otomatis", "$pct% hasil stor pertama teman masuk ke saldo referral. Stor selanjutnya milik teman 100%.")
            }
            val ref = d.optLong("ref_balance")
            GCard(Modifier.rise(2)) {
                Text("Saldo referral (belum diklaim)", color = GM.Mute, fontSize = 12.sp)
                Text(rp(countUp(ref)), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, color = GM.Ink)
                Text("Klaim untuk memasukkan ke saldo utama, baru bisa ditarik ke e-wallet.", color = GM.Mute, fontSize = 12.sp)
                Spacer(Modifier.height(12.dp))
                GButton("Klaim ke Saldo Utama", enabled = ref > 0 && !vm.busy, color = GM.TileViolet.second) {
                    vm.act("claim_referral", refresh = listOf("referral", "wallet"), successTitle = "Bonus diklaim")
                }
            }
            GCard(Modifier.rise(3)) {
                Text("Total bonus referral (sepanjang waktu)", color = GM.Mute, fontSize = 12.sp)
                Text(rp(d.optLong("total")), fontSize = 22.sp, fontWeight = FontWeight.ExtraBold, color = GM.TileViolet.second)
                val paid = d.optInt("paid")
                Text(if (paid > 0) "$paid teman sudah memberi bonus." else "Belum ada teman yang menyetor.", color = GM.Mute, fontSize = 12.sp)
            }
            GCard(Modifier.rise(4)) {
                SectionTitle("Link referral kamu")
                Spacer(Modifier.height(8.dp))
                val link = d.optString("link")
                Box(Modifier.fillMaxWidth().clip(RoundedCornerShape(14.dp)).background(GM.Bg).padding(12.dp)) {
                    Text(link, fontFamily = FontFamily.Monospace, fontSize = 12.sp, color = GM.Ink2)
                }
                Spacer(Modifier.height(10.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedButton(
                        onClick = { clip.setText(AnnotatedString(link)); Toast.makeText(ctx, "Link disalin.", Toast.LENGTH_SHORT).show() },
                        modifier = Modifier.weight(1f), shape = RoundedCornerShape(14.dp),
                    ) { Text("Salin", fontWeight = FontWeight.Bold) }
                    OutlinedButton(
                        onClick = {
                            val i = Intent(Intent.ACTION_SEND).apply { type = "text/plain"; putExtra(Intent.EXTRA_TEXT, d.optString("share_text")) }
                            ctx.startActivity(Intent.createChooser(i, "Bagikan lewat"))
                        },
                        modifier = Modifier.weight(1f), shape = RoundedCornerShape(14.dp),
                    ) { Text("Bagikan", fontWeight = FontWeight.Bold) }
                }
            }
            GCard(Modifier.rise(5)) {
                SectionTitle("Kartu bagikan")
                Spacer(Modifier.height(10.dp))
                val userName = vm.home?.optJSONObject("user")?.optString("name").orEmpty()
                val card = remember(d, userName) { ShareCard.render(userName, d.optString("code"), d.optString("link")) }
                androidx.compose.foundation.Image(
                    bitmap = card.asImageBitmap(), contentDescription = "Kartu undangan",
                    modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)),
                )
                Spacer(Modifier.height(12.dp))
                val shareText = d.optString("share_text")
                val openUrl = { url: String ->
                    try { ctx.startActivity(Intent(Intent.ACTION_VIEW, android.net.Uri.parse(url))) }
                    catch (e: Exception) { Toast.makeText(ctx, "Tidak ada aplikasi yang bisa membukanya.", Toast.LENGTH_SHORT).show() }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    Box(Modifier.weight(1f)) {
                        GButton("WhatsApp", color = GM.Green) {
                            openUrl("https://wa.me/?text=" + java.net.URLEncoder.encode(shareText, "UTF-8"))
                        }
                    }
                    OutlinedButton(
                        onClick = {
                            openUrl(
                                "https://t.me/share/url?url=" + java.net.URLEncoder.encode(d.optString("link"), "UTF-8") +
                                    "&text=" + java.net.URLEncoder.encode("Ayo gabung Glitch Mail, setor Gmail dapat saldo!", "UTF-8"),
                            )
                        },
                        modifier = Modifier.weight(1f).height(50.dp), shape = RoundedCornerShape(16.dp),
                    ) { Text("Telegram", fontWeight = FontWeight.Bold) }
                }
                Spacer(Modifier.height(10.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedButton(
                        onClick = { try { ShareCard.share(ctx, card, shareText) } catch (e: Exception) { Toast.makeText(ctx, "Gagal membagikan gambar.", Toast.LENGTH_SHORT).show() } },
                        modifier = Modifier.weight(1f).height(50.dp), shape = RoundedCornerShape(16.dp),
                    ) { Text("Bagikan", fontWeight = FontWeight.Bold) }
                    OutlinedButton(
                        onClick = {
                            val ok = try { ShareCard.saveToGallery(ctx, card) } catch (e: Exception) { false }
                            if (ok) Toast.makeText(ctx, "Gambar disimpan di galeri (Pictures/GlitchMail).", Toast.LENGTH_SHORT).show()
                            else try { ShareCard.share(ctx, card, shareText) } catch (e: Exception) { Toast.makeText(ctx, "Gagal menyimpan gambar.", Toast.LENGTH_SHORT).show() }
                        },
                        modifier = Modifier.weight(1f).height(50.dp), shape = RoundedCornerShape(16.dp),
                    ) { Text("Unduh gambar", fontWeight = FontWeight.Bold) }
                }
            }
            GCard(Modifier.rise(5)) {
                SectionTitle("Daftar undangan teman")
                Spacer(Modifier.height(10.dp))
                val fr = d.optJSONArray("friends").objs()
                if (fr.isEmpty()) EmptyState(Icons.Filled.Group, "Belum ada teman bergabung.")
                fr.forEachIndexed { i, f ->
                    if (i > 0) Spacer(Modifier.height(12.dp))
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Avatar(f.optString("name"), null, 40.dp)
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(f.optString("name"), fontWeight = FontWeight.SemiBold, color = GM.Ink)
                            Text("Bergabung ${f.optString("joined")}", color = GM.Mute, fontSize = 11.sp)
                        }
                        if (f.isNull("bonus")) {
                            StatusPill("pending")
                        } else {
                            Box(Modifier.clip(RoundedCornerShape(99.dp)).background(GM.TileGreen.first).padding(horizontal = 10.dp, vertical = 4.dp)) {
                                Text("+${rp(f.optLong("bonus"))}", color = GM.TileGreen.second, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun StepRow(n: String, title: String, text: String) {
    Row(verticalAlignment = Alignment.Top) {
        Box(Modifier.size(30.dp).clip(CircleShape).background(GM.TileViolet.first), contentAlignment = Alignment.Center) {
            Text(n, color = GM.TileViolet.second, fontWeight = FontWeight.ExtraBold)
        }
        Spacer(Modifier.width(12.dp))
        Column {
            Text(title, fontWeight = FontWeight.Bold, color = GM.Ink)
            Text(text, color = GM.Mute, fontSize = 12.sp)
        }
    }
}

/* ---------- Leaderboard ---------- */

@Composable
fun LeaderboardScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["leaderboard"]
    val keys = listOf("week", "month", "all")
    var idx by rememberSaveable { mutableStateOf(1) }
    SubScaffold("Leaderboard", onBack) {
        Box(Modifier.rise(0)) { Hero(Icons.Filled.EmojiEvents, "Leaderboard", "Penyetor dan referrer terbaik Glitch Mail.", GM.TileRose) }
        Segmented(listOf("Mingguan", "Bulanan", "Semua waktu"), idx) { i ->
            idx = i
            vm.load("leaderboard", "&p=" + keys[i])
        }
        if (d == null) {
            SkeletonList(4, 70.dp)
        } else {
            val rw = d.optJSONArray("reward")
            if (rw != null && rw.length() >= 3) {
                Notice("Hadiah: juara 1 ${rp(rw.optLong(0))}, juara 2 ${rp(rw.optLong(1))}, juara 3 ${rp(rw.optLong(2))}. Dibayar Owner ke saldo setelah periode berakhir.", GM.TileAmber, Icons.Filled.CardGiftcard)
            }
            val top = d.optJSONArray("top").objs()
            GCard(Modifier.rise(1)) {
                SectionTitle("Top Penyetor Gmail")
                Text(d.optString("period_note"), color = GM.Mute, fontSize = 12.sp)
                Spacer(Modifier.height(12.dp))
                if (top.isEmpty()) EmptyState(Icons.Filled.EmojiEvents, "Belum ada setoran disetujui pada periode ini.")
                if (top.size >= 3) Podium(top.take(3))
                top.drop(if (top.size >= 3) 3 else 0).forEach { r ->
                    Spacer(Modifier.height(10.dp))
                    RankRow(r.optInt("rank"), r.optString("name"), r.str("avatar_url"), "${r.optInt("count")} setoran", r.optBoolean("me"), r.str("level"))
                }
            }
            val refs = d.optJSONArray("referrers").objs()
            GCard(Modifier.rise(2)) {
                SectionTitle("Top Referrer")
                Spacer(Modifier.height(10.dp))
                if (refs.isEmpty()) EmptyState(Icons.Filled.Group, "Belum ada referrer.")
                refs.forEachIndexed { i, r ->
                    if (i > 0) Spacer(Modifier.height(10.dp))
                    RankRow(r.optInt("rank"), r.optString("name"), r.str("avatar_url"), "${rp(r.optLong("total"))} · ${r.optInt("friends")} teman", r.optBoolean("me"), null)
                }
            }
        }
    }
}

@Composable
private fun Podium(top: List<JSONObject>) {
    // urutan tampil: juara 2, juara 1, juara 3
    val order = listOf(top[1], top[0], top[2])
    val heights = listOf(70.dp, 100.dp, 54.dp)
    val colors = listOf(Color(0xFF94A3B8), Color(0xFFF5B301), Color(0xFFD08040))
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.Bottom) {
        order.forEachIndexed { i, r ->
            Column(Modifier.weight(1f), horizontalAlignment = Alignment.CenterHorizontally) {
                Avatar(r.optString("name"), r.str("avatar_url"), if (i == 1) 56.dp else 46.dp)
                Spacer(Modifier.height(6.dp))
                Text(r.optString("name"), fontWeight = FontWeight.Bold, fontSize = 12.sp, color = GM.Ink, maxLines = 1)
                Text("${r.optInt("count")} setoran", color = GM.Mute, fontSize = 11.sp)
                Spacer(Modifier.height(6.dp))
                PodiumBlock(heights[i], colors[i], r.optInt("rank"), i * 120)
            }
        }
    }
}

@Composable
private fun PodiumBlock(h: Dp, color: Color, rank: Int, delayMs: Int) {
    val a = remember { Animatable(0f) }
    LaunchedEffect(Unit) { a.animateTo(1f, tween(700, delayMillis = delayMs, easing = FastOutSlowInEasing)) }
    Box(
        Modifier.fillMaxWidth().padding(horizontal = 4.dp).height(h * a.value).clip(RoundedCornerShape(topStart = 14.dp, topEnd = 14.dp)).background(color),
        contentAlignment = Alignment.TopCenter,
    ) { Text("$rank", color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 22.sp, modifier = Modifier.padding(top = 8.dp)) }
}

@Composable
private fun RankRow(rank: Int, name: String, avatar: String?, sub: String, me: Boolean, level: String?) {
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(if (me) GM.TileBlue.first else Color.Transparent).padding(8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text("$rank", fontWeight = FontWeight.ExtraBold, color = GM.Mute, modifier = Modifier.width(26.dp), textAlign = TextAlign.Center)
        Avatar(name, avatar, 40.dp)
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f)) {
            Text(name + if (me) "  (kamu)" else "", fontWeight = FontWeight.Bold, color = GM.Ink, fontSize = 14.sp)
            Text(listOfNotNull(level, sub).joinToString(" · "), color = GM.Mute, fontSize = 11.sp)
        }
    }
}

/* ---------- Harga, Rules, FAQ ---------- */

@Composable
fun HargaScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["harga"]
    SubScaffold("Harga", onBack) {
        if (d == null) {
            SkeletonBlock(220.dp)
        } else {
            GCard(Modifier.rise(0)) {
                Column(Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
                    Tile(Icons.Filled.LocalOffer, GM.TileAmber, 60.dp)
                    Spacer(Modifier.height(10.dp))
                    Text(
                        "HARGA PER AKUN" + if (d.optBoolean("level_on")) " · LEVEL ${d.optString("level_name").uppercase()}" else "",
                        color = GM.Mute, fontSize = 12.sp, fontWeight = FontWeight.Bold,
                    )
                    Text(rp(countUp(d.optLong("price"))), fontSize = 36.sp, fontWeight = FontWeight.ExtraBold, color = GM.Brand)
                    Text("Berapa pun jumlah setoranmu", color = GM.Mute, fontSize = 12.sp)
                }
                val tiers = d.optJSONArray("tiers").objs()
                if (tiers.isNotEmpty()) {
                    Spacer(Modifier.height(14.dp))
                    tiers.forEach { t ->
                        FactRow("${t.optString("name")}: ${t.optInt("at")} setoran disetujui → harga +${t.optInt("pct")}%")
                        Spacer(Modifier.height(8.dp))
                    }
                }
                Spacer(Modifier.height(6.dp))
                FactRow("Saldo bertambah otomatis setelah setoran di-ACC.")
                Spacer(Modifier.height(8.dp))
                FactRow("Minimal penarikan ${rp(d.optLong("min_withdraw"))}.")
                Spacer(Modifier.height(8.dp))
                FactRow("Undang teman, dapat ${d.optInt("referral_percent")}% bonus dari setoran pertamanya.")
                Spacer(Modifier.height(16.dp))
                GButton("Stor Gmail Sekarang") { vm.selectTab(2) }
            }
        }
    }
}

@Composable
private fun FactRow(text: String) {
    Row(verticalAlignment = Alignment.Top) {
        Icon(Icons.Filled.CheckCircle, null, tint = GM.Green, modifier = Modifier.size(18.dp))
        Spacer(Modifier.width(8.dp))
        Text(text, color = GM.Ink2, fontSize = 13.sp)
    }
}

/** Ikon bagian Rules dari nama ikon website (Font Awesome) ke ikon Material. */
private fun ruleIcon(name: String): ImageVector = when (name) {
    "envelope" -> Icons.Filled.Email
    "money-bill-wave" -> Icons.Filled.Payments
    "shield-halved" -> Icons.Filled.Shield
    "triangle-exclamation" -> Icons.Filled.Warning
    "ban" -> Icons.Filled.Block
    "clock" -> Icons.Filled.Schedule
    "check" -> Icons.Filled.CheckCircle
    "user-group" -> Icons.Filled.Group
    "gift" -> Icons.Filled.CardGiftcard
    "headset" -> Icons.Filled.Headset
    "lock" -> Icons.Filled.Lock
    "star" -> Icons.Filled.Star
    "wallet" -> Icons.Filled.AccountBalanceWallet
    "scroll" -> Icons.Filled.MenuBook
    "bullhorn" -> Icons.Filled.Campaign
    else -> Icons.Filled.Info
}

private val INVISIBLE = Regex("[\\u200B-\\u200F\\u2028-\\u202F\\u2060-\\u206F\\u2800\\u3164\\uFEFF\\u00AD]")

/** Bersihkan satu baris rules: buang karakter tak terlihat, rapikan spasi. Kosong => dibuang oleh pemanggil. */
private fun cleanRule(s: String): String =
    INVISIBLE.replace(s.replace("&nbsp;", " ", ignoreCase = true), "").replace('\u00A0', ' ').replace(Regex("[ \\t]{2,}"), " ").trim()

/** **teks** menjadi tebal, sama seperti website. */
private fun boldText(s: String, base: Color, bold: Color): AnnotatedString = buildAnnotatedString {
    val parts = s.split("**")
    // Jumlah ** ganjil (tidak berpasangan) => tampilkan apa adanya, jangan tebalkan sisanya.
    val paired = parts.size % 2 == 1
    parts.forEachIndexed { i, part ->
        val isBold = paired && i % 2 == 1
        withStyle(SpanStyle(color = if (isBold) bold else base, fontWeight = if (isBold) FontWeight.ExtraBold else null)) {
            append(if (!paired && i > 0) "**$part" else part)
        }
    }
}

@Composable
fun RulesScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["rules"]
    SubScaffold("Rules", onBack) {
        if (d == null) {
            SkeletonList(3, 130.dp)
        } else {
            val rules = d.optJSONArray("rules").objs()
            // Header seperti website: ikon di tengah + judul "Rules".
            Column(Modifier.fillMaxWidth().rise(0), horizontalAlignment = Alignment.CenterHorizontally) {
                Tile(Icons.Filled.MenuBook, GM.TileSky, 60.dp)
                Spacer(Modifier.height(8.dp))
                Text("Rules", fontWeight = FontWeight.ExtraBold, fontSize = 24.sp, color = GM.Ink)
            }
            var shown = 0
            rules.forEachIndexed { i, r ->
                // 'rich' (aplikasi 3.4.2+) memuat **tebal**; server lama hanya punya 'lines'.
                val raw = (r.optJSONArray("rich") ?: r.optJSONArray("lines")).strs()
                val lines = raw.map { cleanRule(it) }.filter { it.isNotEmpty() }
                if (lines.isEmpty()) return@forEachIndexed
                shown++
                val dot = if (i % 2 == 0) GM.Brand else GM.Green
                GCard(Modifier.rise(i)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(ruleIcon(r.optString("icon")), null, tint = dot, modifier = Modifier.size(22.dp))
                        Spacer(Modifier.width(10.dp))
                        Text(r.optString("title"), fontWeight = FontWeight.ExtraBold, color = GM.Ink, fontSize = 16.sp, modifier = Modifier.weight(1f))
                    }
                    Spacer(Modifier.height(4.dp))
                    lines.forEach { l ->
                        Spacer(Modifier.height(10.dp))
                        Row(verticalAlignment = Alignment.Top) {
                            Box(Modifier.padding(top = 6.dp, start = 2.dp).size(9.dp).clip(CircleShape).background(dot))
                            Spacer(Modifier.width(12.dp))
                            Text(boldText(l, GM.Ink2, GM.Ink), fontSize = 14.sp, lineHeight = 20.sp, modifier = Modifier.weight(1f))
                        }
                    }
                }
            }
            if (shown == 0) GCard { EmptyState(Icons.Filled.MenuBook, "Rules belum diisi oleh Owner.") }
        }
    }
}

@Composable
fun FaqScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["faq"]
    var open by remember { mutableStateOf(-1) }
    SubScaffold("FAQ", onBack) {
        if (d == null) {
            SkeletonList(4, 70.dp)
        } else {
            val rows = d.optJSONArray("faq").objs()
            if (rows.isEmpty()) GCard { EmptyState(Icons.Filled.Help, "FAQ belum diisi oleh Owner.") }
            rows.forEachIndexed { i, f ->
                val rot by animateFloatAsState(if (open == i) 180f else 0f, tween(250), label = "faqrot")
                GCard(Modifier.rise(i).animateContentSize()) {
                    Row(Modifier.fillMaxWidth().pressable { open = if (open == i) -1 else i }, verticalAlignment = Alignment.CenterVertically) {
                        Text(f.optString("q"), fontWeight = FontWeight.Bold, color = GM.Ink, modifier = Modifier.weight(1f))
                        Icon(Icons.Filled.ExpandMore, null, tint = GM.Mute, modifier = Modifier.rotate(rot))
                    }
                    if (open == i) {
                        Spacer(Modifier.height(8.dp))
                        Text(f.optString("a"), color = GM.Ink2, fontSize = 13.sp)
                    }
                }
            }
        }
    }
}
