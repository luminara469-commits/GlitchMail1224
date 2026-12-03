package com.glitchmods.glitchmail

import androidx.compose.foundation.border
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowDownward
import androidx.compose.material.icons.filled.ArrowUpward
import androidx.compose.material.icons.filled.CardGiftcard
import androidx.compose.material.icons.filled.Circle
import androidx.compose.material.icons.filled.History
import androidx.compose.material.icons.filled.Payments
import androidx.compose.material.icons.filled.Receipt
import androidx.compose.material.icons.filled.Replay
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material.icons.filled.Email
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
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
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import coil.compose.AsyncImage
import coil.request.ImageRequest
import org.json.JSONObject

/** Tombol pilihan dengan penanda yang bergeser mulus. */
@Composable
fun Segmented(options: List<String>, selected: Int, onSelect: (Int) -> Unit) {
    BoxWithConstraints(Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(Color(0xFFE6EBF6)).padding(4.dp)) {
        val w = maxWidth / options.size
        val x by animateDpAsState(w * selected, spring(dampingRatio = 0.8f, stiffness = 400f), label = "seg")
        Box(Modifier.offset(x = x).width(w).height(40.dp).clip(RoundedCornerShape(12.dp)).background(GM.Card))
        Row {
            options.forEachIndexed { i, o ->
                Box(Modifier.weight(1f).height(40.dp).pressable { onSelect(i) }, contentAlignment = Alignment.Center) {
                    Text(o, color = if (i == selected) GM.Brand else GM.Mute, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                }
            }
        }
    }
}

/* ---------- Riwayat ---------- */

@Composable
fun HistoryScreen(vm: AppViewModel) {
    val d = vm.data["history"]
    var seg by rememberSaveable { mutableStateOf(0) }
    var appealFor by remember { mutableStateOf<Int?>(null) }
    var proof by remember { mutableStateOf<String?>(null) }

    Column(
        Modifier.fillMaxSize().luxAmbient().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 8.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Box(Modifier.rise(0)) { Hero(Icons.Filled.History, "Riwayat", "Semua riwayat setoran dan penarikan saldo kamu.", GM.TileIndigo) }
        Box(Modifier.rise(1)) { Segmented(listOf("Setoran Gmail", "Penarikan"), seg) { seg = it } }
        if (d == null) {
            SkeletonList(4)
        } else {
            AnimatedContent(seg, transitionSpec = { fadeIn(tween(220)) togetherWith fadeOut(tween(120)) }, label = "hist") { s ->
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    if (s == 0) {
                        val subs = d.optJSONArray("submissions").objs()
                        if (subs.isEmpty()) GCard { EmptyState(Icons.Filled.Email, "Belum ada riwayat setoran.") }
                        subs.forEachIndexed { i, r ->
                            GCard(Modifier.rise(i)) {
                                SubmissionRow(r.optString("email"), r.optString("time"), r.optString("status"))
                                r.str("reason")?.let { Text("Alasan: $it", color = GM.Rose, fontSize = 12.sp, modifier = Modifier.padding(top = 8.dp)) }
                                r.str("appeal")?.let { Text("Banding: $it", color = GM.TileAmber.second, fontSize = 12.sp, modifier = Modifier.padding(top = 4.dp)) }
                                if (r.optBoolean("can_appeal")) {
                                    TextButton(onClick = { appealFor = r.optInt("id") }) { Text("Ajukan banding", color = GM.Brand, fontWeight = FontWeight.Bold) }
                                }
                            }
                        }
                    } else {
                        val wds = d.optJSONArray("withdrawals").objs()
                        if (wds.isEmpty()) GCard { EmptyState(Icons.Filled.Payments, "Belum ada penarikan.") }
                        wds.forEachIndexed { i, r ->
                            GCard(Modifier.rise(i)) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Tile(Icons.Filled.Payments, GM.TileGreen, 40.dp)
                                    Spacer(Modifier.width(12.dp))
                                    Column(Modifier.weight(1f)) {
                                        Text(r.optString("method"), fontWeight = FontWeight.Bold, color = GM.Ink)
                                        if (r.optString("account_name").isNotBlank()) Text("a.n. " + r.optString("account_name"), fontSize = 12.sp, color = GM.Ink2)
                                        Text(r.optString("account"), fontFamily = FontFamily.Monospace, fontSize = 12.sp, color = GM.Ink2)
                                        Text(r.optString("time"), color = GM.Mute, fontSize = 11.sp)
                                    }
                                    Column(horizontalAlignment = Alignment.End) {
                                        Text(rp(r.optLong("amount")), fontWeight = FontWeight.ExtraBold, color = GM.Ink)
                                        Spacer(Modifier.height(4.dp))
                                        StatusPill(r.optString("status"))
                                    }
                                }
                                r.str("reason")?.let { Text("Alasan: $it", color = GM.Rose, fontSize = 12.sp, modifier = Modifier.padding(top = 8.dp)) }
                                r.str("proof_url")?.let { u ->
                                    TextButton(onClick = { proof = u }) { Text("Lihat bukti transfer", color = GM.Brand, fontWeight = FontWeight.Bold) }
                                }
                            }
                        }
                    }
                }
            }
        }
        Spacer(Modifier.height(8.dp))
    }

    appealFor?.let { id -> AppealDialog(vm, id) { appealFor = null } }
    proof?.let { url -> ProofDialog(vm, url) { proof = null } }
}

@Composable
private fun AppealDialog(vm: AppViewModel, id: Int, onClose: () -> Unit) {
    var msg by remember { mutableStateOf("") }
    Dialog(onDismissRequest = onClose) {
        Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
            Column(Modifier.padding(20.dp)) {
                Text("Ajukan banding", fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink)
                Text("Jelaskan kenapa setoran ini seharusnya diterima.", color = GM.Mute, fontSize = 13.sp)
                Spacer(Modifier.height(12.dp))
                GField(msg, { msg = it.take(300) }, "Alasan banding", multiline = true)
                Spacer(Modifier.height(14.dp))
                GButton("Kirim banding", enabled = !vm.busy && msg.trim().length >= 5) {
                    vm.act("appeal", JSONObject().put("id", id).put("message", msg), refresh = listOf("history"), successTitle = "Banding terkirim") { onClose() }
                }
                TextButton(onClick = onClose, modifier = Modifier.fillMaxWidth()) { Text("Batal", color = GM.Mute) }
            }
        }
    }
}

@Composable
private fun ProofDialog(vm: AppViewModel, url: String, onClose: () -> Unit) {
    val ctx = LocalContext.current
    Dialog(onDismissRequest = onClose) {
        Card(shape = RoundedCornerShape(24.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
            Column(Modifier.padding(12.dp)) {
                AsyncImage(
                    model = ImageRequest.Builder(ctx).data(url)
                        .addHeader("X-Auth-Token", vm.authToken() ?: "")
                        .addHeader("X-App-Version", BuildConfig.VERSION_CODE.toString()).build(),
                    contentDescription = "Bukti transfer", contentScale = ContentScale.Fit,
                    modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)),
                )
                TextButton(onClick = onClose, modifier = Modifier.fillMaxWidth()) { Text("Tutup", color = GM.Brand, fontWeight = FontWeight.Bold) }
            }
        }
    }
}

/* ---------- Dompet ---------- */

@Composable
fun WalletScreen(vm: AppViewModel) {
    val d = vm.data["wallet"]
    var showWd by remember { mutableStateOf(false) }

    Column(
        Modifier.fillMaxSize().luxAmbient().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 8.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        if (d == null) {
            SkeletonBlock(130.dp)
            SkeletonBlock(120.dp)
            SkeletonList(3, 64.dp)
        } else {
            val bal = d.optLong("balance")
            val min = d.optLong("min_withdraw")
            val held = d.optLong("held")
            val kurang = (min - bal).coerceAtLeast(0)
            val shown = countUp(bal)

            Column(
                Modifier.rise(0).fillMaxWidth()
                    .shadow(20.dp, RoundedCornerShape(28.dp), ambientColor = Color(0xFF1B3BB8).copy(alpha = 0.55f), spotColor = Color(0xFF3B2FD0).copy(alpha = 0.65f))
                    .clip(RoundedCornerShape(28.dp))
                    .background(Brush.linearGradient(Lux.Night, start = Offset.Zero, end = Offset(900f, 1100f)))
                    .auroraSheen(a = Color(0xFF7FB2FF).copy(alpha = 0.22f), b = Color(0xFFB794F6).copy(alpha = 0.30f))
                    .drawBehind {
                        drawCircle(Color.White.copy(alpha = 0.07f), radius = 120.dp.toPx(), center = Offset(size.width, 0f))
                        drawCircle(Color.White.copy(alpha = 0.05f), radius = 80.dp.toPx(), center = Offset(0f, size.height))
                    }
                    .border(
                        1.dp,
                        Brush.linearGradient(listOf(Color(0xFFF6D06F).copy(alpha = 0.85f), Color.White.copy(alpha = 0.08f), Color(0xFFF6D06F).copy(alpha = 0.55f))),
                        RoundedCornerShape(28.dp),
                    )
                    .padding(20.dp)
            ) {
                Text("SALDO UTAMA", color = Color(0xFFF6D06F), fontSize = 11.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 2.sp)
                Spacer(Modifier.height(4.dp))
                Text(rp(shown), color = Color.White, fontSize = 34.sp, fontWeight = FontWeight.ExtraBold)
                val note = d.optString("note")
                if (note.isNotBlank()) Text("Proses penarikan: $note", color = Color.White.copy(alpha = 0.85f), fontSize = 12.sp)
            }

            d.str("emergency")?.let { Box(Modifier.rise(1)) { Notice(it, GM.TileRose, Icons.Filled.Warning) } }

            GCard(Modifier.rise(1)) {
                SectionTitle("Status penarikan")
                Spacer(Modifier.height(10.dp))
                if (kurang > 0) {
                    AnimBar(if (min > 0) bal.toFloat() / min else 1f)
                    Spacer(Modifier.height(8.dp))
                    Text("Kurang ${rp(kurang)} lagi untuk bisa tarik saldo (minimal ${rp(min)}).", color = GM.Ink2, fontSize = 13.sp)
                } else {
                    Text("Saldo sudah memenuhi minimal penarikan ${rp(min)}.", color = GM.Ink2, fontSize = 13.sp)
                    if (held > 0) {
                        Spacer(Modifier.height(8.dp))
                        Notice("${rp(held)} masih ditahan ${d.optInt("hold_hours")} jam setelah setoran disetujui.", GM.TileAmber)
                    }
                    Spacer(Modifier.height(14.dp))
                    GButton("Tarik Saldo", color = GM.Green) { showWd = true }
                }
            }

            val ref = d.optLong("ref_balance")
            if (ref > 0) {
                GCard(Modifier.rise(2)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Tile(Icons.Filled.CardGiftcard, GM.TileViolet)
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text("Saldo referral belum diklaim", color = GM.Mute, fontSize = 12.sp)
                            Text(rp(ref), fontWeight = FontWeight.ExtraBold, color = GM.Ink, fontSize = 18.sp)
                        }
                        TextButton(onClick = { vm.open(Route.Referral) }) { Text("Klaim", color = GM.TileViolet.second, fontWeight = FontWeight.Bold) }
                    }
                }
            }

            GCard(Modifier.rise(3)) {
                SectionTitle("Mutasi saldo")
                Spacer(Modifier.height(10.dp))
                val tx = d.optJSONArray("transactions").objs()
                if (tx.isEmpty()) EmptyState(Icons.Filled.Receipt, "Belum ada mutasi saldo.")
                tx.forEachIndexed { i, t ->
                    if (i > 0) Spacer(Modifier.height(12.dp))
                    val amt = t.optLong("amount")
                    val (icon, c) = when (t.optString("type")) {
                        "deposit" -> Icons.Filled.ArrowDownward to GM.TileGreen
                        "withdrawal" -> Icons.Filled.ArrowUpward to GM.TileRose
                        "referral_claim" -> Icons.Filled.CardGiftcard to GM.TileViolet
                        "refund" -> Icons.Filled.Replay to GM.TileAmber
                        else -> Icons.Filled.Circle to GM.TileSlate
                    }
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Tile(icon, c, 40.dp)
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(t.optString("detail"), fontWeight = FontWeight.SemiBold, color = GM.Ink, fontSize = 14.sp)
                            Text(t.optString("time"), color = GM.Mute, fontSize = 11.sp)
                        }
                        Text(
                            (if (amt >= 0) "+" else "−") + rp(kotlin.math.abs(amt)),
                            color = if (amt >= 0) GM.Green else GM.Rose, fontWeight = FontWeight.ExtraBold, fontSize = 14.sp,
                        )
                    }
                }
            }
        }
        Spacer(Modifier.height(8.dp))
    }

    if (showWd && d != null) WithdrawDialog(vm, d) { showWd = false }
}

@Composable
private fun WithdrawDialog(vm: AppViewModel, d: JSONObject, onClose: () -> Unit) {
    val methods = d.optJSONArray("methods").strs()
    var method by rememberSaveable { mutableStateOf(methods.firstOrNull() ?: "") }
    var accountName by rememberSaveable { mutableStateOf("") }
    var account by rememberSaveable { mutableStateOf("") }
    var amount by rememberSaveable { mutableStateOf("") }
    val avail = (d.optLong("balance") - d.optLong("held")).coerceAtLeast(0)
    val min = d.optLong("min_withdraw")

    Dialog(onDismissRequest = onClose) {
        Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
            Column(Modifier.padding(20.dp).verticalScroll(rememberScrollState())) {
                Text("Tarik Saldo", fontWeight = FontWeight.ExtraBold, fontSize = 20.sp, color = GM.Ink)
                Text("Bisa ditarik sekarang: ${rp(avail)}", color = GM.Mute, fontSize = 13.sp)
                Spacer(Modifier.height(14.dp))
                GDropdown(method, methods, "Bank / e-wallet tujuan") { method = it }
                Spacer(Modifier.height(12.dp))
                GField(accountName, { accountName = it.take(100) }, "Atas nama (sesuai rekening / e-wallet)")
                Spacer(Modifier.height(10.dp))
                GField(account, { account = it.filter { c -> c.isDigit() || c == '+' }.take(30) }, "Nomor rekening / e-wallet", keyboard = KeyboardType.Number)
                Spacer(Modifier.height(10.dp))
                GField(amount, { amount = it.filter { c -> c.isDigit() }.take(12) }, "Nominal (Rp)", keyboard = KeyboardType.Number)
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    ChoiceChip("Minimal", false) { amount = min.toString() }
                    ChoiceChip("Semua", false) { amount = avail.toString() }
                }
                Spacer(Modifier.height(16.dp))
                val amt = amount.toLongOrNull() ?: 0L
                GButton("Ajukan Penarikan", enabled = !vm.busy && account.length >= 5 && accountName.trim().length >= 2 && amt >= min && amt > 0 && method.isNotBlank(), color = GM.Green) {
                    vm.act(
                        "withdraw", JSONObject().put("method", method).put("account", account).put("account_name", accountName.trim()).put("amount", amt),
                        refresh = listOf("wallet", "history"), successTitle = "Penarikan diajukan",
                    ) { onClose() }
                }
                TextButton(onClick = onClose, modifier = Modifier.fillMaxWidth()) { Text("Batal", color = GM.Mute) }
            }
        }
    }
}
