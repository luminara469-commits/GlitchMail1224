package com.glitchmods.glitchmail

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
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.draw.clip
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.Layers
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Send
import androidx.compose.material.icons.filled.Visibility
import androidx.compose.material.icons.filled.VisibilityOff
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.foundation.BorderStroke
import org.json.JSONObject

@Composable
fun StorScreen(vm: AppViewModel) {
    val d = vm.data["stor_info"]
    var email by rememberSaveable { mutableStateOf("") }
    var secret by rememberSaveable { mutableStateOf("") }
    var hide by rememberSaveable { mutableStateOf(false) }

    Column(
        Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 16.dp, vertical = 8.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Box(Modifier.rise(0)) { Hero(Icons.Filled.Send, "Stor Gmail", "Kirim pengajuan, tunggu di-ACC, saldo langsung bertambah.", GM.TileBlue) }
        if (d == null) {
            SkeletonBlock(120.dp)
            SkeletonBlock(320.dp)
        } else {
            val emergency = d.str("emergency")
            val mt = d.optJSONObject("maintenance")
            val blocked = d.str("blocked")
            val locked = emergency != null || mt != null || blocked != null
            if (emergency != null) Box(Modifier.rise(1)) { Notice(emergency, GM.TileRose, Icons.Filled.Warning) }
            if (mt != null) Box(Modifier.rise(1)) { Notice(mt.optString("title") + ". " + mt.optString("message") + " Saldo dan penarikan tetap bisa dipakai.", GM.TileAmber, Icons.Filled.Build) }
            if (blocked != null) Box(Modifier.rise(1)) { Notice("Batas setoran tercapai. $blocked", GM.TileRose, Icons.Filled.Lock) }

            QuotaCard(d.optJSONArray("quota").objs())

            if (!locked) {
                GCard(Modifier.rise(2)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        SectionTitle("Form Setoran")
                        Spacer(Modifier.weight(1f))
                        Box(Modifier.clip(RoundedCornerShape(99.dp)).background(GM.TileGreen.first).padding(horizontal = 10.dp, vertical = 4.dp)) {
                            Text("${rp(d.optLong("price"))} / setoran", color = GM.TileGreen.second, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                    val note = d.optString("note")
                    if (note.isNotBlank()) {
                        Spacer(Modifier.height(10.dp))
                        Notice(note)
                    }
                    Spacer(Modifier.height(12.dp))
                    GField(email, { email = it.trim() }, "Email pengajuan", icon = Icons.Filled.Email, keyboard = KeyboardType.Email)
                    Spacer(Modifier.height(10.dp))
                    GField(
                        secret, { secret = it }, "Password setoran", icon = Icons.Filled.Lock,
                        trailing = {
                            IconButton(onClick = { hide = !hide }) {
                                Icon(if (hide) Icons.Filled.Visibility else Icons.Filled.VisibilityOff, "Tampilkan/sembunyikan")
                            }
                        },
                        visual = if (hide) PasswordVisualTransformation() else VisualTransformation.None,
                    )
                    Spacer(Modifier.height(6.dp))
                    Text("Password terlihat saat diketik dan dapat dilihat Owner, Admin, dan Reseller untuk verifikasi. Minimal 8 karakter.", color = GM.Mute, fontSize = 12.sp)
                    Spacer(Modifier.height(14.dp))
                    GButton("Kirim Pengajuan", enabled = !vm.busy && email.contains("@") && secret.length >= 8) {
                        vm.act(
                            "stor_submit", JSONObject().put("email", email).put("secret", secret),
                            refresh = listOf("stor_info", "history"), successTitle = "Setoran terkirim",
                        ) { email = ""; secret = "" }
                    }
                }
            }

            if (d.isNull("bulk_maintenance")) {
                OutlinedButton(
                    onClick = { vm.open(Route.StorBulk) }, modifier = Modifier.rise(3).fillMaxWidth().height(52.dp),
                    shape = RoundedCornerShape(16.dp), border = BorderStroke(1.dp, GM.Line),
                ) {
                    Icon(Icons.Filled.Layers, null, tint = GM.Brand)
                    Spacer(Modifier.width(8.dp))
                    Text("Setor banyak sekaligus", color = GM.Brand, fontWeight = FontWeight.Bold)
                }
            }

            GCard(Modifier.rise(4)) {
                SectionTitle("Setoran terakhir")
                Spacer(Modifier.height(10.dp))
                val recent = d.optJSONArray("recent").objs()
                if (recent.isEmpty()) EmptyState(Icons.Filled.Email, "Belum ada setoran. Pengajuan pertamamu akan muncul di sini.")
                recent.forEachIndexed { i, r ->
                    if (i > 0) Spacer(Modifier.height(10.dp))
                    SubmissionRow(r.optString("email"), r.optString("time"), r.optString("status"))
                }
            }
        }
        Spacer(Modifier.height(8.dp))
    }
}

@Composable
fun SubmissionRow(email: String, time: String, status: String) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Tile(Icons.Filled.Email, GM.TileBlue, 40.dp)
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f)) {
            Text(email, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.SemiBold, fontSize = 13.sp, color = GM.Ink, maxLines = 1)
            Text(time, color = GM.Mute, fontSize = 11.sp)
        }
        StatusPill(status)
    }
}

@Composable
private fun QuotaCard(rows: List<JSONObject>) {
    if (rows.isEmpty()) return
    GCard(Modifier.rise(1)) {
        SectionTitle("Kuota setoran")
        rows.forEach { r ->
            val used = r.optInt("used")
            val limit = r.optInt("limit").coerceAtLeast(1)
            Spacer(Modifier.height(12.dp))
            Row {
                Text(r.optString("label"), color = GM.Ink2, fontSize = 13.sp, modifier = Modifier.weight(1f))
                Text("$used / $limit", fontWeight = FontWeight.Bold, color = GM.Ink, fontSize = 13.sp)
            }
            Spacer(Modifier.height(6.dp))
            AnimBar(
                used.toFloat() / limit,
                brush = if (used >= limit) Brush.horizontalGradient(listOf(GM.Rose, GM.Rose)) else GM.Grad,
            )
            Text("Reset ${r.optString("reset")}", color = GM.Mute, fontSize = 11.sp)
        }
    }
}

@Composable
fun StorBulkScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["stor_info"]
    var text by rememberSaveable { mutableStateOf("") }
    val max = d?.optInt("bulk_max", 30) ?: 30
    val mt = d?.optJSONObject("bulk_maintenance")
    val report = vm.bulkReport
    SubScaffold("Setor Massal", onBack) {
        Box(Modifier.rise(0)) { Hero(Icons.Filled.Layers, "Setor Massal", "Tempel banyak email sekaligus, satu baris satu akun.", GM.TileBlue) }
        if (mt != null) Notice(mt.optString("title") + ". " + mt.optString("message"), GM.TileAmber, Icons.Filled.Build)
        if (report != null) {
            val ok = report.optJSONArray("ok_list").strs()
            val bad = report.optJSONArray("bad_list").objs()
            GCard(Modifier.rise(0)) {
                Notice("${ok.size} berhasil dikirim, ${bad.size} gagal.", if (bad.isEmpty()) GM.TileGreen else GM.TileAmber)
                bad.forEach { b ->
                    Spacer(Modifier.height(8.dp))
                    Text(b.optString("item") + " — " + b.optString("why"), color = GM.Rose, fontSize = 12.sp)
                }
            }
        }
        GCard(Modifier.rise(1)) {
            GField(text, { text = it }, "Daftar email & password (maks. $max baris)", multiline = true)
            Spacer(Modifier.height(6.dp))
            Text(
                "Satu akun per baris: email lalu password, dipisah spasi, koma, atau |. Password minimal 8 karakter. Email yang sudah pernah disetor dan melebihi kuota akan dilewati.",
                color = GM.Mute, fontSize = 12.sp,
            )
            Spacer(Modifier.height(14.dp))
            GButton("Kirim Semua", enabled = !vm.busy && text.isNotBlank() && mt == null) {
                vm.act("stor_bulk", JSONObject().put("bulk", text), refresh = listOf("stor_info", "history"), showDialog = false) { j ->
                    vm.setBulkReport(j)
                    text = j.optJSONArray("bad_list").objs().joinToString("\n") { it.optString("item") }
                }
            }
        }
    }
}
