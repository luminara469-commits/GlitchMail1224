package com.glitchmods.glitchmail

import android.content.Intent
import android.net.Uri
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountBalanceWallet
import androidx.compose.material.icons.filled.AdminPanelSettings
import androidx.compose.material.icons.filled.Block
import androidx.compose.material.icons.filled.Campaign
import androidx.compose.material.icons.filled.ContentCopy
import androidx.compose.material.icons.filled.Forum
import androidx.compose.material.icons.filled.Gavel
import androidx.compose.material.icons.filled.Group
import androidx.compose.material.icons.filled.History
import androidx.compose.material.icons.filled.Insights
import androidx.compose.material.icons.filled.Payments
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Send
import androidx.compose.material.icons.filled.VerifiedUser
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Checkbox
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import org.json.JSONObject
import java.net.URLEncoder

/* ---------- Komponen bersama ---------- */

@Composable
private fun PillBtn(text: String, color: Color, enabled: Boolean = true, onClick: () -> Unit) {
    Box(
        Modifier.clip(RoundedCornerShape(12.dp)).background(if (enabled) color else GM.Line)
            .pressable { if (enabled) onClick() }.padding(horizontal = 14.dp, vertical = 9.dp)
    ) { Text(text, color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.sp) }
}

@Composable
private fun FilterRow(options: List<Pair<String, String>>, selected: String, onSelect: (String) -> Unit) {
    Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        options.forEach { (k, label) -> ChoiceChip(label, selected == k) { onSelect(k) } }
    }
}

@Composable
private fun SearchBox(value: String, onChange: (String) -> Unit, hint: String) {
    GField(value, onChange, hint, icon = Icons.Filled.Search)
}

@Composable
private fun CopyText(text: String, mono: Boolean = true, label: String? = null) {
    val clip = LocalClipboardManager.current
    val ctx = LocalContext.current
    Row(verticalAlignment = Alignment.CenterVertically) {
        Column(Modifier.weight(1f)) {
            if (label != null) Text(label, color = GM.Mute, fontSize = 10.sp)
            Text(text, fontFamily = if (mono) FontFamily.Monospace else null, fontSize = 13.sp, color = GM.Ink, fontWeight = FontWeight.SemiBold)
        }
        IconButton(onClick = { clip.setText(AnnotatedString(text)); Toast.makeText(ctx, "Disalin.", Toast.LENGTH_SHORT).show() }) {
            Icon(Icons.Filled.ContentCopy, "Salin", tint = GM.Mute)
        }
    }
}

@Composable
private fun ConfirmDialog(text: String, onYes: () -> Unit, onDismiss: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss, title = { Text("Konfirmasi") }, text = { Text(text) },
        confirmButton = { TextButton(onClick = { onDismiss(); onYes() }) { Text("Ya", color = GM.Brand, fontWeight = FontWeight.Bold) } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Batal") } },
    )
}

/** Penanda kecil (Diblokir, Perangkat sama, Risiko, dst). */
@Composable
private fun Flag(text: String, tone: Pair<Color, Color>) {
    Box(Modifier.clip(RoundedCornerShape(8.dp)).background(tone.first).padding(horizontal = 8.dp, vertical = 3.dp)) {
        Text(text, color = tone.second, fontSize = 10.sp, fontWeight = FontWeight.Bold)
    }
}

/**
 * Hapus riwayat (khusus Owner, sama seperti website): centang sebagian lalu "Hapus terpilih",
 * atau "Hapus semua" berdasarkan cakupan. Hanya baris yang sudah selesai yang bisa dihapus.
 */
@Composable
private fun HistoryDeleteBar(
    selected: androidx.compose.runtime.snapshots.SnapshotStateList<Int>, finalIds: List<Int>, noun: String, doneWord: String,
    onDelSelected: (List<Int>) -> Unit, onDelAll: (String) -> Unit,
) {
    var scopeDlg by remember { mutableStateOf(false) }
    var scope by remember { mutableStateOf<String?>(null) }
    var confirmSel by remember { mutableStateOf(false) }
    GCard {
        Text("Hapus riwayat $noun (khusus Owner)", fontWeight = FontWeight.Bold, color = GM.Ink)
        Text("Hilang juga dari riwayat member dan tidak bisa dikembalikan. Saldo member tidak berubah.", color = GM.Mute, fontSize = 12.sp)
        Spacer(Modifier.height(8.dp))
        Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            if (finalIds.isNotEmpty()) {
                PillBtn(if (selected.size == finalIds.size) "Batal pilih" else "Pilih semua yang selesai", GM.Mute) {
                    if (selected.size == finalIds.size) selected.clear() else { selected.clear(); selected.addAll(finalIds) }
                }
            }
            if (selected.isNotEmpty()) PillBtn("Hapus ${selected.size} terpilih", GM.Rose) { confirmSel = true }
            PillBtn("Hapus semua…", GM.Rose) { scopeDlg = true }
        }
    }
    if (confirmSel) {
        ConfirmDialog("Hapus ${selected.size} riwayat $noun yang dipilih? Tidak bisa dikembalikan. Saldo member tidak berubah.", { onDelSelected(selected.toList()) }) { confirmSel = false }
    }
    if (scopeDlg) {
        Dialog(onDismissRequest = { scopeDlg = false }) {
            Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
                Column(Modifier.padding(20.dp)) {
                    Text("Hapus semua riwayat $noun", fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink)
                    Spacer(Modifier.height(6.dp))
                    Text("Pilih status yang dihapus. Berlaku untuk SEMUA data, bukan hanya yang tampil di layar ini.", color = GM.Mute, fontSize = 12.sp)
                    Spacer(Modifier.height(12.dp))
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        ChoiceChip("Semua $doneWord", false) { scopeDlg = false; scope = "approved" }
                        ChoiceChip("Semua Ditolak", false) { scopeDlg = false; scope = "rejected" }
                        ChoiceChip("$doneWord + Ditolak", false) { scopeDlg = false; scope = "both" }
                    }
                    TextButton(onClick = { scopeDlg = false }, modifier = Modifier.fillMaxWidth()) { Text("Batal", color = GM.Mute) }
                }
            }
        }
    }
    scope?.let { sc ->
        ConfirmDialog("Hapus SEMUA riwayat $noun dengan status yang dipilih (bukan hanya yang tampil di layar ini)? Tidak bisa dikembalikan. Saldo member tidak berubah.", { onDelAll(sc) }) { scope = null }
    }
}

/** Dialog alasan tolak: pilih template atau tulis sendiri. */
@Composable
private fun ReasonDialog(title: String, templates: List<String>, withBlacklist: Boolean, onConfirm: (String, Boolean) -> Unit, onDismiss: () -> Unit) {
    var reason by remember { mutableStateOf("") }
    var bl by remember { mutableStateOf(false) }
    Dialog(onDismissRequest = onDismiss) {
        Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
            Column(Modifier.padding(20.dp).verticalScroll(rememberScrollState())) {
                Text(title, fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink)
                if (templates.isNotEmpty()) {
                    Spacer(Modifier.height(10.dp))
                    Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        templates.forEach { t -> ChoiceChip(t, reason == t) { reason = t } }
                    }
                }
                Spacer(Modifier.height(10.dp))
                GField(reason, { reason = it.take(200) }, "Alasan (opsional)")
                if (withBlacklist) {
                    Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(top = 6.dp)) {
                        Checkbox(checked = bl, onCheckedChange = { bl = it })
                        Text("Masukkan email ke daftar hitam", fontSize = 13.sp, color = GM.Ink2)
                    }
                }
                Spacer(Modifier.height(12.dp))
                GButton("Tolak", color = GM.Rose) { onDismiss(); onConfirm(reason.trim(), bl) }
                TextButton(onClick = onDismiss, modifier = Modifier.fillMaxWidth()) { Text("Batal", color = GM.Mute) }
            }
        }
    }
}

/* ---------- Beranda staf ---------- */

@Composable
fun StaffCard(vm: AppViewModel) {
    val c = vm.data["s_overview"]?.optJSONObject("counts")
    GCard(Modifier.rise(2).pressable { vm.open(Route.Staff) }) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Tile(Icons.Filled.AdminPanelSettings, GM.TileIndigo)
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text("Panel Staf", fontWeight = FontWeight.ExtraBold, color = GM.Ink)
                Text(
                    if (c == null) "Ketuk untuk membuka" else "${c.optInt("review")} setoran · ${c.optInt("withdrawals")} withdraw · ${c.optInt("chat_waiting")} chat menunggu",
                    color = GM.Mute, fontSize = 12.sp,
                )
            }
            if (vm.staffBadge > 0) Box(Modifier.clip(RoundedCornerShape(99.dp)).background(GM.Rose).padding(horizontal = 9.dp, vertical = 3.dp)) {
                Text(vm.staffBadge.toString(), color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.sp)
            }
        }
    }
}

@Composable
fun StaffHubScreen(vm: AppViewModel, onBack: () -> Unit) {
    val o = vm.data["s_overview"]
    val ctx = LocalContext.current
    SubScaffold("Panel Staf", onBack) {
        Box(Modifier.rise(0)) { Hero(Icons.Filled.AdminPanelSettings, "Panel Staf", "Masuk sebagai ${vm.staffRole.replaceFirstChar { it.uppercase() }}", GM.TileIndigo) }
        if (o == null) {
            SkeletonBlock(140.dp)
            SkeletonBlock(200.dp)
        } else {
            val perms = o.optJSONArray("perms").strs()
            val c = o.optJSONObject("counts")
            val t = o.optJSONObject("today")
            GCard(Modifier.rise(1)) {
                SectionTitle("Perlu ditangani")
                Spacer(Modifier.height(12.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    if ("review" in perms) StatBox("Setoran", c?.optInt("review") ?: 0, GM.TileAmber, Modifier.weight(1f)) { vm.open(Route.StaffReview) }
                    if ("withdrawals" in perms) StatBox("Withdraw", c?.optInt("withdrawals") ?: 0, GM.TileGreen, Modifier.weight(1f)) { vm.open(Route.StaffWd) }
                }
                Spacer(Modifier.height(10.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    if ("banding" in perms) StatBox("Banding", c?.optInt("appeals") ?: 0, GM.TileRose, Modifier.weight(1f)) { vm.open(Route.StaffAppeals) }
                    if ("chat_admin" in perms) StatBox("Chat menunggu", c?.optInt("chat_waiting") ?: 0, GM.TileBlue, Modifier.weight(1f)) { vm.open(Route.StaffChat) }
                }
            }
            GCard(Modifier.rise(2)) {
                Text("Hari ini: ${t?.optInt("approved") ?: 0} setoran disetujui · ${t?.optInt("new_members") ?: 0} member baru · ${rp((t?.optLong("paid") ?: 0))} dibayar", color = GM.Ink2, fontSize = 13.sp)
            }
            GCard(Modifier.rise(3)) {
                SectionTitle("Menu staf")
                Spacer(Modifier.height(12.dp))
                val menus = o.optJSONArray("menus").objs()
                val items = ArrayList<MenuItem>()
                // Semua menu staf dari server (sama dengan website, sesuai izin & tampilan aktif).
                menus.forEach { m -> items.add(MenuItem(faIcon(m.optString("icon")), panelTone(m.optString("color")), m.optString("label")) { vm.openMenu(m.optString("key")) }) }
                if (menus.isEmpty() && "review" in perms) items.add(MenuItem(Icons.Filled.VerifiedUser, GM.TileAmber, "Review") { vm.open(Route.StaffReview) })
                if (menus.isEmpty() && "withdrawals" in perms) items.add(MenuItem(Icons.Filled.Payments, GM.TileGreen, "Withdraw") { vm.open(Route.StaffWd) })
                if (menus.isEmpty() && "chat_admin" in perms) items.add(MenuItem(Icons.Filled.Forum, GM.TileBlue, "Live Chat") { vm.open(Route.StaffChat) })
                if (menus.isEmpty() && "banding" in perms) items.add(MenuItem(Icons.Filled.Gavel, GM.TileRose, "Banding") { vm.open(Route.StaffAppeals) })
                if (menus.isEmpty() && "users" in perms) items.add(MenuItem(Icons.Filled.Group, GM.TileViolet, "Pengguna") { vm.open(Route.StaffUsers) })
                if (menus.isEmpty() && "pengumuman" in perms) items.add(MenuItem(Icons.Filled.Campaign, GM.TileSky, "Pengumuman") { vm.open(Route.StaffAnn) })
                if (menus.isEmpty() && "stats" in perms) items.add(MenuItem(Icons.Filled.Insights, GM.TileIndigo, "Statistik") { vm.open(Route.StaffStats) })
                if (menus.isEmpty() && "kelola_blacklist" in perms) items.add(MenuItem(Icons.Filled.Block, GM.TileSlate, "Daftar Hitam") { vm.open(Route.StaffBlacklist) })
                if (menus.isEmpty() && "audit" in perms) items.add(MenuItem(Icons.Filled.History, GM.TileTeal, "Log") { vm.open(Route.StaffAudit) })
                MenuGrid(items)
            }
        }
    }
}

@Composable
private fun StatBox(label: String, n: Int, c: Pair<Color, Color>, modifier: Modifier, onClick: () -> Unit) {
    Column(modifier.clip(RoundedCornerShape(18.dp)).background(c.first).pressable(onClick).padding(14.dp)) {
        Text(countUp(n.toLong()).toString(), fontSize = 26.sp, fontWeight = FontWeight.ExtraBold, color = c.second)
        Text(label, fontSize = 12.sp, color = GM.Ink2)
    }
}

/* ---------- Review setoran ---------- */

@Composable
fun StaffReviewScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["s_review"]
    var filter by remember { mutableStateOf("pending") }
    var q by remember { mutableStateOf("") }
    val selected = remember { mutableStateListOf<Int>() }
    val delSel = remember { mutableStateListOf<Int>() }
    var rejectFor by remember { mutableStateOf<List<Int>?>(null) }
    var confirm by remember { mutableStateOf<Pair<String, () -> Unit>?>(null) }
    LaunchedEffect(filter, q) {
        if (q.isNotEmpty()) delay(350)
        selected.clear()
        delSel.clear()
        vm.sload("review", "&status=$filter&q=" + URLEncoder.encode(q, "UTF-8"))
    }
    SubScaffold("Review Setoran", onBack) {
        val cnt = d?.optJSONObject("counts")
        FilterRow(
            listOf("pending" to "Menunggu (${cnt?.optInt("pending") ?: 0})", "approved" to "Disetujui (${cnt?.optInt("approved") ?: 0})",
                "rejected" to "Ditolak (${cnt?.optInt("rejected") ?: 0})", "all" to "Semua"), filter,
        ) { filter = it }
        SearchBox(q, { q = it }, "Cari nama atau email")
        if (selected.isNotEmpty()) {
            GCard {
                Text("${selected.size} dipilih", fontWeight = FontWeight.Bold, color = GM.Ink)
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    PillBtn("ACC terpilih", GM.Green) {
                        val ids = selected.toList()
                        confirm = "ACC ${ids.size} setoran sekaligus?" to {
                            vm.sact("review_act", JSONObject().put("action", "bulk_approve").put("ids", org.json.JSONArray(ids)), listOf("review"))
                            selected.clear()
                        }
                    }
                    PillBtn("Tolak terpilih", GM.Rose) { rejectFor = selected.toList() }
                }
            }
        }
        if (d == null) {
            SkeletonList(4, 120.dp)
        } else {
            val rows = d.optJSONArray("rows").objs()
            if (rows.isEmpty()) GCard { EmptyState(Icons.Filled.VerifiedUser, "Tidak ada setoran pada filter ini.") }
            val pendingIds = rows.filter { it.optString("status") == "pending" }.map { it.optInt("id") }
            if (pendingIds.size > 1) {
                TextButton(onClick = { if (selected.size == pendingIds.size) selected.clear() else { selected.clear(); selected.addAll(pendingIds) } }) {
                    Text(if (selected.size == pendingIds.size) "Batal pilih semua" else "Pilih semua menunggu", color = GM.Brand, fontWeight = FontWeight.Bold)
                }
            }
            if (d.optBoolean("can_delete") && filter != "pending") {
                val doneIds = rows.filter { it.optString("status") != "pending" }.map { it.optInt("id") }
                HistoryDeleteBar(delSel, doneIds, "setoran", "Disetujui", { ids ->
                    vm.sact("review_act", JSONObject().put("action", "del_selected").put("del_ids", org.json.JSONArray(ids)), listOf("review"))
                    delSel.clear()
                }, { sc ->
                    vm.sact("review_act", JSONObject().put("action", "del_all").put("scope", sc), listOf("review"))
                    delSel.clear()
                })
            }
            rows.forEachIndexed { i, r ->
                val id = r.optInt("id")
                val pending = r.optString("status") == "pending"
                GCard(Modifier.rise(i)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        if (pending) Checkbox(checked = id in selected, onCheckedChange = { if (it) selected.add(id) else selected.remove(id) })
                        else if (d.optBoolean("can_delete")) Checkbox(checked = id in delSel, onCheckedChange = { if (it) delSel.add(id) else delSel.remove(id) })
                        Column(Modifier.weight(1f)) {
                            Text(r.optString("name"), fontWeight = FontWeight.Bold, color = GM.Ink)
                            Text(r.optString("time") + (r.str("reviewer")?.let { " · oleh $it" } ?: ""), color = GM.Mute, fontSize = 11.sp)
                        }
                        StatusPill(r.optString("status"))
                    }
                    CopyText(r.optString("email"), label = "EMAIL")
                    CopyText(r.optString("password"), label = "PASSWORD")
                    r.str("reason")?.let { Text("Alasan: $it", color = GM.Rose, fontSize = 12.sp) }
                    if (pending) {
                        Spacer(Modifier.height(8.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            PillBtn("ACC", GM.Green) { confirm = "ACC ${r.optString("email")}? Saldo pengaju bertambah." to { vm.sact("review_act", JSONObject().put("action", "approve").put("id", id), listOf("review")) } }
                            PillBtn("Tolak", GM.Rose) { rejectFor = listOf(id) }
                            if (r.optInt("user_id") > 0) PillBtn("Catatan", GM.Mute) { vm.openPanel("catatan", "&u=" + r.optInt("user_id")) }
                        }
                    }
                }
            }
        }
    }
    rejectFor?.let { ids ->
        ReasonDialog("Tolak ${ids.size} setoran", d?.optJSONArray("templates").strs(), ids.size == 1, { reason, bl ->
            if (ids.size == 1) vm.sact("review_act", JSONObject().put("action", if (bl) "reject_bl" else "reject").put("id", ids[0]).put("reason", reason), listOf("review"))
            else vm.sact("review_act", JSONObject().put("action", "bulk_reject").put("ids", org.json.JSONArray(ids)).put("reason", reason), listOf("review"))
            selected.clear()
        }) { rejectFor = null }
    }
    confirm?.let { c -> ConfirmDialog(c.first, c.second) { confirm = null } }
}

/* ---------- Withdraw ---------- */

@Composable
fun StaffWdScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["s_wd"]
    var filter by remember { mutableStateOf("open") }
    val delSel = remember { mutableStateListOf<Int>() }
    LaunchedEffect(filter) { delSel.clear() }
    var rejectFor by remember { mutableStateOf<Int?>(null) }
    var confirm by remember { mutableStateOf<Pair<String, () -> Unit>?>(null) }
    var proofView by remember { mutableStateOf<String?>(null) }
    val proofs = remember { mutableStateMapOf<Int, Uri>() }
    var target by remember { mutableStateOf(0) }
    val pick = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri -> if (uri != null && target > 0) proofs[target] = uri }
    SubScaffold("Withdraw", onBack) {
        val cnt = d?.optJSONObject("counts")
        FilterRow(
            listOf("open" to "Perlu diproses", "paid" to "Dibayar (${cnt?.optInt("paid") ?: 0})", "rejected" to "Ditolak (${cnt?.optInt("rejected") ?: 0})", "all" to "Semua"), filter,
        ) { filter = it }
        if (d == null) {
            SkeletonList(3, 150.dp)
        } else {
            val rows = d.optJSONArray("rows").objs().filter {
                when (filter) {
                    "open" -> it.optString("status") == "pending" || it.optString("status") == "processing"
                    "all" -> true
                    else -> it.optString("status") == filter
                }
            }
            if (rows.isEmpty()) GCard { EmptyState(Icons.Filled.Payments, "Tidak ada withdraw pada filter ini.") }
            if (d.optBoolean("can_delete") && filter != "open") {
                val doneIds = rows.filter { it.optString("status") == "paid" || it.optString("status") == "rejected" }.map { it.optInt("id") }
                HistoryDeleteBar(delSel, doneIds, "withdraw", "Dibayar", { ids ->
                    vm.sact("wd_act", JSONObject().put("action", "del_selected").put("del_ids", org.json.JSONArray(ids)), listOf("wd"))
                    delSel.clear()
                }, { sc ->
                    vm.sact("wd_act", JSONObject().put("action", "del_all").put("scope", sc), listOf("wd"))
                    delSel.clear()
                })
            }
            rows.forEachIndexed { i, r ->
                val id = r.optInt("id")
                val ui = r.optString("ui")
                GCard(Modifier.rise(i)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        if (d.optBoolean("can_delete") && (r.optString("status") == "paid" || r.optString("status") == "rejected")) {
                            Checkbox(checked = id in delSel, onCheckedChange = { if (it) delSel.add(id) else delSel.remove(id) })
                        }
                        Tile(Icons.Filled.AccountBalanceWallet, GM.TileGreen, 40.dp)
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(r.optString("name"), fontWeight = FontWeight.Bold, color = GM.Ink)
                            Text(r.optString("time") + (r.str("reviewer")?.let { " · $it" } ?: ""), color = GM.Mute, fontSize = 11.sp)
                        }
                        Column(horizontalAlignment = Alignment.End) {
                            Text(rp(r.optLong("amount")), fontWeight = FontWeight.ExtraBold, color = GM.Ink)
                            StatusPill(r.optString("status"))
                        }
                    }
                    if (r.optString("account_name").isNotBlank()) CopyText(r.optString("account_name"), mono = false, label = "ATAS NAMA")
                    CopyText(r.optString("account"), label = r.optString("method").uppercase() + " · NO. REKENING")
                    if (r.optBoolean("needs_owner")) Text("Perlu persetujuan Owner", color = GM.TileAmber.second, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                    if (r.optBoolean("two_step")) Text("Nominal besar: perlu persetujuan 2 tahap" + (r.str("approver")?.let { " (tahap 1: $it)" } ?: ""), color = GM.TileAmber.second, fontSize = 12.sp)
                    r.str("reason")?.let { Text("Alasan: $it", color = GM.Rose, fontSize = 12.sp) }
                    r.str("proof_url")?.let { u -> TextButton(onClick = { proofView = u }) { Text("Lihat bukti transfer", color = GM.Brand, fontWeight = FontWeight.Bold) } }
                    val open = r.optString("status") == "pending" || r.optString("status") == "processing"
                    if (open) {
                        Spacer(Modifier.height(6.dp))
                        when {
                            ui == "wait_owner" -> Text("Menunggu persetujuan Owner.", color = GM.Mute, fontSize = 12.sp)
                            ui == "wait_other" -> Text("Menunggu staf lain/Owner untuk membayar.", color = GM.Mute, fontSize = 12.sp)
                            ui == "approve1" -> Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                PillBtn("Setujui tahap 1", GM.Green) { vm.sact("wd_act", JSONObject().put("id", id).put("action", "approve1"), listOf("wd")) }
                                PillBtn("Tolak", GM.Rose) { rejectFor = id }
                            }
                            else -> Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.horizontalScroll(rememberScrollState())) {
                                    if (r.optBoolean("owner_ok")) PillBtn("Setujui (Owner)", GM.Brand) { vm.sact("wd_act", JSONObject().put("id", id).put("action", "owner_ok"), listOf("wd")) }
                                    if (r.optString("status") == "pending" && !r.optBoolean("owner_ok")) PillBtn("Proses", GM.TileSky.second) { vm.sact("wd_act", JSONObject().put("id", id).put("action", "processing"), listOf("wd")) }
                                    PillBtn(if (proofs[id] != null) "Bukti dipilih ✓" else "Pilih bukti", GM.Mute) { target = id; pick.launch("image/*") }
                                }
                                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                    PillBtn("Dibayar", GM.Green) {
                                        confirm = "Tandai ${rp(r.optLong("amount"))} untuk ${r.optString("name")} sudah dibayar?" to {
                                            val u = proofs[id]
                                            if (u != null) vm.upload("staff.php", "wd_act", mapOf("id" to id.toString(), "action" to "paid"), "proof", u, refresh = listOf("s_wd"), successTitle = "Dibayar")
                                            else vm.sact("wd_act", JSONObject().put("id", id).put("action", "paid"), listOf("wd"), "Dibayar")
                                            proofs.remove(id)
                                        }
                                    }
                                    PillBtn("Tolak", GM.Rose) { rejectFor = id }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    rejectFor?.let { id ->
        ReasonDialog("Tolak withdraw", d?.optJSONArray("templates").strs(), false, { reason, _ ->
            vm.sact("wd_act", JSONObject().put("id", id).put("action", "reject").put("reason", reason), listOf("wd"))
        }) { rejectFor = null }
    }
    confirm?.let { c -> ConfirmDialog(c.first, c.second) { confirm = null } }
    proofView?.let { u ->
        Dialog(onDismissRequest = { proofView = null }) {
            Card(shape = RoundedCornerShape(24.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
                Column(Modifier.padding(12.dp)) {
                    AuthImage(vm, Config.BASE_URL + u, Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)))
                    TextButton(onClick = { proofView = null }, modifier = Modifier.fillMaxWidth()) { Text("Tutup", color = GM.Brand, fontWeight = FontWeight.Bold) }
                }
            }
        }
    }
}

/* ---------- Banding ---------- */

@Composable
fun StaffAppealsScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["s_appeals"]
    SubScaffold("Banding", onBack) {
        if (d == null) {
            SkeletonList(3, 150.dp)
        } else {
            val pending = d.optJSONArray("pending").objs()
            val done = d.optJSONArray("done").objs()
            SectionTitle("Menunggu keputusan (${pending.size})")
            if (pending.isEmpty()) GCard { EmptyState(Icons.Filled.Gavel, "Tidak ada banding yang menunggu.") }
            pending.forEachIndexed { i, a ->
                var reply by remember(a) { mutableStateOf("") }
                GCard(Modifier.rise(i)) {
                    Text(a.optString("name"), fontWeight = FontWeight.Bold, color = GM.Ink)
                    CopyText(a.optString("email"), label = "EMAIL")
                    Text("Ditolak" + (a.str("rejected_by")?.let { " oleh $it" } ?: "") + (a.str("reject_reason")?.let { ": $it" } ?: ""), color = GM.Rose, fontSize = 12.sp)
                    Spacer(Modifier.height(6.dp))
                    Text("“${a.optString("message")}”", color = GM.Ink2, fontSize = 13.sp)
                    Text(a.optString("time"), color = GM.Mute, fontSize = 11.sp)
                    Spacer(Modifier.height(10.dp))
                    GField(reply, { reply = it.take(200) }, "Balasan untuk member (opsional)")
                    Spacer(Modifier.height(10.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        PillBtn("Terima (periksa ulang)", GM.Green) { vm.sact("appeal_decide", JSONObject().put("id", a.optInt("id")).put("decision", "accept").put("reply", reply), listOf("appeals")) }
                        PillBtn("Tolak", GM.Rose) { vm.sact("appeal_decide", JSONObject().put("id", a.optInt("id")).put("decision", "reject").put("reply", reply), listOf("appeals")) }
                    }
                }
            }
            if (done.isNotEmpty()) {
                SectionTitle("Sudah diputuskan")
                GCard {
                    done.forEachIndexed { i, a ->
                        if (i > 0) Spacer(Modifier.height(10.dp))
                        Text(a.optString("name") + " · " + a.optString("email"), fontWeight = FontWeight.SemiBold, color = GM.Ink, fontSize = 13.sp)
                        Text((if (a.optBoolean("accepted")) "Diterima" else "Ditolak") + (a.str("reply")?.let { " — $it" } ?: "") + " · " + a.optString("time"), color = GM.Mute, fontSize = 11.sp)
                    }
                }
            }
        }
    }
}

/* ---------- Pengguna ---------- */

@Composable
fun StaffUsersScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["s_users"]
    var q by remember { mutableStateOf("") }
    var role by remember { mutableStateOf("") }
    var flag by remember { mutableStateOf("") }
    var sel by remember { mutableStateOf<JSONObject?>(null) }
    LaunchedEffect(q, role, flag) {
        if (q.isNotEmpty()) delay(350)
        vm.sload("users", "&q=" + URLEncoder.encode(q, "UTF-8") + "&role=" + role + "&f=" + flag)
    }
    SubScaffold("Pengguna", onBack) {
        val c = d?.optJSONObject("counts")
        FilterRow(
            listOf("" to "Semua", "member" to "Member (${c?.optInt("member") ?: 0})", "reseller" to "Reseller (${c?.optInt("reseller") ?: 0})",
                "admin" to "Admin (${c?.optInt("admin") ?: 0})", "owner" to "Owner"), role,
        ) { role = it }
        FilterRow(
            listOf("" to "Semua status", "dup" to "Terduga ganda (${c?.optInt("dup") ?: 0})", "risk" to "Berisiko (${c?.optInt("risk") ?: 0})",
                "blocked" to "Diblokir (${c?.optInt("blocked") ?: 0})"), flag,
        ) { flag = it }
        SearchBox(q, { q = it }, "Cari nama atau email")
        if (d == null) {
            SkeletonList(4, 80.dp)
        } else {
            val rows = d.optJSONArray("rows").objs()
            if (rows.isEmpty()) GCard { EmptyState(Icons.Filled.Group, "Pengguna tidak ditemukan.") }
            rows.forEachIndexed { i, u ->
                GCard(Modifier.rise(i).pressable { sel = u }) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Avatar(u.optString("name"), u.str("avatar_url"), 44.dp)
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(u.optString("name"), fontWeight = FontWeight.Bold, color = GM.Ink, maxLines = 1)
                            Text(u.optString("email"), color = GM.Mute, fontSize = 12.sp, maxLines = 1)
                            Text(
                                u.optString("role").replaceFirstChar { it.uppercase() } + " · " + rp(u.optLong("balance")) + " · referral " + rp(u.optLong("ref_balance")) + " · gabung ${u.optString("joined")}",
                                color = GM.Ink2, fontSize = 11.sp,
                            )
                            Row(Modifier.horizontalScroll(rememberScrollState()).padding(top = 6.dp), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                if (u.optBoolean("is_root")) Flag("Root", GM.TileViolet)
                                if (u.optBoolean("blocked")) Flag("Diblokir", GM.TileRose)
                                if (u.optInt("dup_dev") > 0) Flag("Perangkat sama ${u.optInt("dup_dev")} akun", GM.TileAmber)
                                else if (u.optInt("dup_ip") > 0) Flag("IP daftar sama", GM.TileSky)
                                if (u.optBoolean("totp")) Flag("2FA", GM.TileGreen)
                                u.optJSONObject("risk")?.let { rk ->
                                    val tone = when (rk.optString("label")) { "Bahaya" -> GM.TileRose; "Waspada" -> GM.TileAmber; else -> GM.TileGreen }
                                    Flag("Risiko: " + rk.optString("label"), tone)
                                }
                                if (!u.optBoolean("verified")) Flag("Email belum verifikasi", GM.TileSky)
                            }
                        }
                    }
                }
            }
        }
    }
    sel?.let { u ->
        Dialog(onDismissRequest = { sel = null }) {
            Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
                Column(Modifier.padding(20.dp).verticalScroll(rememberScrollState())) {
                    Text(u.optString("name"), fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink)
                    Text(u.optString("email"), color = GM.Mute, fontSize = 12.sp)
                    val id = u.optInt("id")
                    val why = u.optJSONObject("risk")?.optJSONArray("why").strs()
                    if (why.isNotEmpty()) {
                        Spacer(Modifier.height(8.dp))
                        Text("Indikator risiko: " + why.joinToString(", "), color = GM.TileAmber.second, fontSize = 12.sp)
                    }
                    Spacer(Modifier.height(14.dp))
                    if (u.optString("role") == "member") {
                        GButton("Catatan member", color = GM.Mute) { sel = null; vm.openPanel("catatan", "&u=$id") }
                        Spacer(Modifier.height(8.dp))
                    }
                    if (u.optBoolean("editable")) {
                        if (u.optBoolean("blocked")) GButton("Buka blokir", color = GM.Green) { sel = null; vm.sact("user_act", JSONObject().put("id", id).put("action", "unblock"), listOf("users")) }
                        else GButton("Blokir akun", color = GM.Rose) { sel = null; vm.sact("user_act", JSONObject().put("id", id).put("action", "block"), listOf("users")) }
                        if (u.optBoolean("totp")) {
                            Spacer(Modifier.height(8.dp))
                            GButton("Reset 2 langkah (2FA)", color = GM.TileAmber.second) { sel = null; vm.sact("user_act", JSONObject().put("id", id).put("action", "reset2fa"), listOf("users")) }
                        }
                        if (d?.optBoolean("can_role") == true) {
                            Spacer(Modifier.height(12.dp))
                            Text("Ubah role", fontWeight = FontWeight.Bold, color = GM.Ink2, fontSize = 13.sp)
                            Spacer(Modifier.height(6.dp))
                            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                listOf("member", "reseller", "admin").forEach { r ->
                                    ChoiceChip(r.replaceFirstChar { it.uppercase() }, u.optString("role") == r) {
                                        sel = null; vm.sact("user_act", JSONObject().put("id", id).put("action", "role").put("role", r), listOf("users"))
                                    }
                                }
                            }
                        }
                    }
                    if (u.optBoolean("views_editable") && d?.optBoolean("can_views") == true) {
                        val cur = remember(id) { mutableStateListOf<String>().apply { addAll(u.optJSONArray("views").strs()) } }
                        Spacer(Modifier.height(12.dp))
                        Text("Boleh ganti tampilan ke", fontWeight = FontWeight.Bold, color = GM.Ink2, fontSize = 13.sp)
                        Spacer(Modifier.height(6.dp))
                        Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            listOf("owner", "admin", "reseller", "member").filter { it != u.optString("role") }.forEach { v ->
                                ChoiceChip(v.replaceFirstChar { it.uppercase() }, v in cur) { if (v in cur) cur.remove(v) else cur.add(v) }
                            }
                        }
                        Spacer(Modifier.height(8.dp))
                        GButton("Simpan tampilan") {
                            sel = null
                            vm.sact("user_act", JSONObject().put("id", id).put("action", "views").put("views", org.json.JSONArray(cur.toList())), listOf("users"))
                        }
                    }
                    TextButton(onClick = { sel = null }, modifier = Modifier.fillMaxWidth()) { Text("Tutup", color = GM.Mute) }
                }
            }
        }
    }
}

/* ---------- Pengumuman ---------- */

@Composable
fun StaffAnnScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["s_ann"]
    var edit by remember { mutableStateOf<JSONObject?>(null) }
    var creating by remember { mutableStateOf(false) }
    var confirm by remember { mutableStateOf<Pair<String, () -> Unit>?>(null) }
    SubScaffold("Pengumuman", onBack) {
        GButton("Buat pengumuman baru") { creating = true }
        if (d == null) {
            SkeletonList(3, 110.dp)
        } else {
            val rows = d.optJSONArray("rows").objs()
            if (rows.isEmpty()) GCard { EmptyState(Icons.Filled.Campaign, "Belum ada pengumuman.") }
            rows.forEachIndexed { i, a ->
                GCard(Modifier.rise(i)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(a.optString("title"), fontWeight = FontWeight.ExtraBold, color = GM.Ink, modifier = Modifier.weight(1f))
                        Switch(checked = a.optBoolean("active"), onCheckedChange = { vm.sact("ann_act", JSONObject().put("action", "toggle").put("id", a.optInt("id")), listOf("ann")) })
                    }
                    Text(a.optString("message"), color = GM.Ink2, fontSize = 13.sp, maxLines = 3)
                    Row {
                        TextButton(onClick = { edit = a }) { Text("Ubah", color = GM.Brand, fontWeight = FontWeight.Bold) }
                        TextButton(onClick = { confirm = "Hapus pengumuman ini?" to { vm.sact("ann_act", JSONObject().put("action", "delete").put("id", a.optInt("id")), listOf("ann")) } }) {
                            Text("Hapus", color = GM.Rose, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        }
    }
    if (creating || edit != null) {
        val a = edit
        var title by remember(a) { mutableStateOf(a?.optString("title") ?: "") }
        var msg by remember(a) { mutableStateOf(a?.optString("message") ?: "") }
        var bt by remember(a) { mutableStateOf(a?.optString("button_text") ?: "") }
        var bu by remember(a) { mutableStateOf(a?.optString("button_url") ?: "") }
        var active by remember(a) { mutableStateOf(a?.optBoolean("active") ?: true) }
        Dialog(onDismissRequest = { creating = false; edit = null }) {
            Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
                Column(Modifier.padding(20.dp).verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(if (a == null) "Pengumuman baru" else "Ubah pengumuman", fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink)
                    GField(title, { title = it.take(120) }, "Judul")
                    GField(msg, { msg = it.take(1000) }, "Isi pengumuman", multiline = true)
                    GField(bt, { bt = it.take(40) }, "Teks tombol (opsional)")
                    GField(bu, { bu = it.take(300) }, "Link tombol https:// (opsional)", keyboard = KeyboardType.Uri)
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Switch(checked = active, onCheckedChange = { active = it })
                        Spacer(Modifier.width(8.dp))
                        Text("Tampilkan ke member", fontSize = 13.sp, color = GM.Ink2)
                    }
                    GButton("Simpan", enabled = title.isNotBlank() && msg.isNotBlank()) {
                        val body = JSONObject().put("action", "save").put("title", title).put("message", msg).put("button_text", bt).put("button_url", bu).put("active", active)
                        if (a != null) body.put("id", a.optInt("id"))
                        creating = false; edit = null
                        vm.sact("ann_act", body, listOf("ann"))
                    }
                    TextButton(onClick = { creating = false; edit = null }, modifier = Modifier.fillMaxWidth()) { Text("Batal", color = GM.Mute) }
                }
            }
        }
    }
    confirm?.let { c -> ConfirmDialog(c.first, c.second) { confirm = null } }
}

/* ---------- Daftar hitam, log, statistik ---------- */

@Composable
fun StaffBlacklistScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["s_blacklist"]
    var email by remember { mutableStateOf("") }
    var reason by remember { mutableStateOf("") }
    SubScaffold("Daftar Hitam", onBack) {
        GCard {
            GField(email, { email = it.trim() }, "Email yang diblokir", keyboard = KeyboardType.Email)
            Spacer(Modifier.height(8.dp))
            GField(reason, { reason = it.take(120) }, "Alasan (opsional)")
            Spacer(Modifier.height(12.dp))
            GButton("Tambah ke daftar hitam", enabled = email.contains("@")) {
                vm.sact("blacklist_act", JSONObject().put("email", email).put("reason", reason), listOf("blacklist")) { email = ""; reason = "" }
            }
        }
        if (d == null) {
            SkeletonList(3, 70.dp)
        } else {
            val rows = d.optJSONArray("rows").objs()
            if (rows.isEmpty()) GCard { EmptyState(Icons.Filled.Block, "Daftar hitam kosong.") }
            rows.forEachIndexed { i, r ->
                GCard(Modifier.rise(i)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text(r.optString("email"), fontFamily = FontFamily.Monospace, fontWeight = FontWeight.SemiBold, fontSize = 13.sp, color = GM.Ink)
                            Text(r.optString("reason").ifBlank { "-" } + " · " + r.optString("time"), color = GM.Mute, fontSize = 11.sp)
                        }
                        TextButton(onClick = { vm.sact("blacklist_act", JSONObject().put("action", "remove").put("id", r.optInt("id")), listOf("blacklist")) }) {
                            Text("Hapus", color = GM.Rose, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun StaffAuditScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["s_audit"]
    var q by remember { mutableStateOf("") }
    var act by remember { mutableStateOf("") }
    var page by remember { mutableStateOf(1) }
    LaunchedEffect(q, act, page) {
        if (q.isNotEmpty()) delay(350)
        vm.sload("audit", "&q=" + URLEncoder.encode(q, "UTF-8") + "&a=" + URLEncoder.encode(act, "UTF-8") + "&p=" + page)
    }
    SubScaffold("Log Aktivitas", onBack) {
        SearchBox(q, { q = it; page = 1 }, "Cari aktivitas atau nama")
        FilterRow(listOf("" to "Semua aksi") + d?.optJSONArray("actions").strs().map { it to it.replace('_', ' ') }, act) { act = it; page = 1 }
        if (d == null) {
            SkeletonList(5, 70.dp)
        } else {
            val rows = d.optJSONArray("rows").objs()
            if (rows.isEmpty()) GCard { EmptyState(Icons.Filled.History, "Belum ada log.") }
            rows.forEachIndexed { i, r ->
                GCard(Modifier.rise(i)) {
                    Text(r.optString("action").replace('_', ' '), fontWeight = FontWeight.Bold, color = GM.Brand, fontSize = 12.sp)
                    if (r.optString("detail").isNotBlank()) Text(r.optString("detail"), color = GM.Ink2, fontSize = 13.sp)
                    Text(r.optString("who") + " (" + r.optString("role") + ") · " + r.optString("time"), color = GM.Mute, fontSize = 11.sp)
                }
            }
            val pages = d.optInt("pages", 1)
            if (pages > 1) {
                Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
                    PillBtn("‹ Sebelumnya", GM.Brand, enabled = page > 1) { page -= 1 }
                    Text("Hal. ${d.optInt("page", page)} / $pages · ${d.optInt("total")} log", color = GM.Mute, fontSize = 12.sp)
                    PillBtn("Berikutnya ›", GM.Brand, enabled = page < pages) { page += 1 }
                }
            }
        }
    }
}

@Composable
fun StaffStatsScreen(vm: AppViewModel, onBack: () -> Unit) {
    val s = vm.data["s_stats"]?.optJSONObject("stats")
    SubScaffold("Statistik", onBack) {
        if (s == null) {
            SkeletonBlock(300.dp)
        } else {
            val items = listOf(
                Triple("Member", s.optLong("members"), false), Triple("Staf", s.optLong("staff"), false),
                Triple("Member baru hari ini", s.optLong("new_today"), false), Triple("Setoran menunggu", s.optLong("sub_pending"), false),
                Triple("Disetujui hari ini", s.optLong("sub_approved_today"), false), Triple("Disetujui bulan ini", s.optLong("sub_approved_month"), false),
                Triple("Disetujui total", s.optLong("sub_approved_all"), false), Triple("Ditolak bulan ini", s.optLong("sub_rejected_month"), false),
                Triple("Withdraw menunggu", s.optLong("wd_pending_amount"), true), Triple("Dibayar bulan ini", s.optLong("wd_paid_month"), true),
                Triple("Dibayar total", s.optLong("wd_paid_all"), true), Triple("Total saldo member", s.optLong("balances"), true),
            )
            items.chunked(2).forEachIndexed { i, pair ->
                Row(Modifier.rise(i), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    pair.forEach { (label, v, money) ->
                        GCard(Modifier.weight(1f)) {
                            Text(label, color = GM.Mute, fontSize = 12.sp)
                            Text(if (money) rp(countUp(v)) else countUp(v).toString(), fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink)
                        }
                    }
                }
            }
        }
    }
}
