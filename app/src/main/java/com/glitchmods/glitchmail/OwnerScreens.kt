package com.glitchmods.glitchmail

import android.content.Context
import android.content.Intent
import android.net.Uri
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
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.RowScope
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountBalance
import androidx.compose.material.icons.filled.Assessment
import androidx.compose.material.icons.filled.Backup
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.CardGiftcard
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.FileDownload
import androidx.compose.material.icons.filled.Forum
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.LocalOffer
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.MenuBook
import androidx.compose.material.icons.filled.PhoneAndroid
import androidx.compose.material.icons.filled.QuestionAnswer
import androidx.compose.material.icons.filled.Send
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Speed
import androidx.compose.material.icons.filled.Storage
import androidx.compose.material.icons.filled.Tune
import androidx.compose.material.icons.filled.VpnKey
import androidx.compose.material.icons.filled.Visibility
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import org.json.JSONObject

/*
 * v3.3.0 — Menu Owner/staf tambahan yang digambar dari JSON server (api/_page.php):
 * Keamanan, Promo, Kelola FAQ, Kelola Rules, Maintenance, Maint. Chat, Pengaturan, Pengawasan,
 * Laporan Telegram, Papan Kendali, Laporan, Audit Saldo.
 * Menu yang sensitif (Backup, Email & Kode, Aplikasi Android, Izin Tampilan, Ekspor CSV) plus Hadiah dan
 * Penyimpanan dibuka di browser website.
 */

private class GenMenu(val key: String, val label: String, val icon: androidx.compose.ui.graphics.vector.ImageVector, val tile: Pair<Color, Color>)

private val NATIVE_MENUS = listOf(
    GenMenu("kendali", "Kendali", Icons.Filled.Speed, GM.TileBlue),
    GenMenu("laporan", "Laporan", Icons.Filled.Assessment, GM.TileGreen),
    GenMenu("audit_saldo", "Audit Saldo", Icons.Filled.AccountBalance, GM.TileGreen),
    GenMenu("maintenance", "Maintenance", Icons.Filled.Build, GM.TileRose),
    GenMenu("chat_maint", "Maint. Chat", Icons.Filled.Forum, GM.TileTeal),
    GenMenu("kelola_promo", "Promo", Icons.Filled.LocalOffer, GM.TileRose),
    GenMenu("kelola_faq", "Kelola FAQ", Icons.Filled.QuestionAnswer, GM.TileTeal),
    GenMenu("kelola_rules", "Kelola Rules", Icons.Filled.MenuBook, GM.TileSky),
    GenMenu("laporan_telegram", "Laporan TG", Icons.Filled.Send, GM.TileBlue),
    GenMenu("pengawasan", "Pengawasan", Icons.Filled.Visibility, GM.TileAmber),
    GenMenu("settings", "Pengaturan", Icons.Filled.Settings, GM.TileSlate),
    GenMenu("keamanan", "Keamanan", Icons.Filled.Lock, GM.TileGreen),
)

/** Menu yang dibuka di browser: kunci izin -> (file web, label). */
private val WEB_MENUS = listOf(
    Triple("lb_reward", "lb_reward.php", "Hadiah"),
    Triple("penyimpanan", "penyimpanan.php", "Penyimpanan"),
    Triple("backup", "backup.php", "Backup"),
    Triple("android", "android.php", "Android"),
    Triple("email_settings", "email_settings.php", "Email&Kode"),
    Triple("izin_tampilan", "izin_tampilan.php", "Izin Tampil"),
    Triple("export", "export.php", "Ekspor CSV"),
)

private fun webIcon(key: String) = when (key) {
    "lb_reward" -> Icons.Filled.CardGiftcard
    "penyimpanan" -> Icons.Filled.Storage
    "backup" -> Icons.Filled.Backup
    "android" -> Icons.Filled.PhoneAndroid
    "email_settings" -> Icons.Filled.Email
    "izin_tampilan" -> Icons.Filled.VpnKey
    else -> Icons.Filled.FileDownload
}

fun openWeb(ctx: Context, file: String) {
    try {
        ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(Config.BASE_URL + file)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    } catch (e: Exception) {
    }
}

/** Tile menu tambahan untuk Panel Staf, mengikuti daftar izin dari server. */
fun ownerMenuItems(vm: AppViewModel, perms: List<String>, ctx: Context): List<MenuItem> {
    val out = ArrayList<MenuItem>()
    NATIVE_MENUS.forEach { m -> if (m.key in perms) out.add(MenuItem(m.icon, m.tile, m.label) { vm.openMenu(m.key) }) }
    WEB_MENUS.forEach { (k, file, label) -> if (k in perms) out.add(MenuItem(webIcon(k), GM.TileSlate, "$label ↗") { openWeb(ctx, file) }) }
    return out
}

/* ---------- Layar generik ---------- */

@Composable
fun StaffGenScreen(vm: AppViewModel, onBack: () -> Unit) {
    val pg = vm.data["s_page"]?.optJSONObject("page")
    val key = pg?.optString("key").orEmpty()
    val ready = pg != null
    SubScaffold(if (ready) pg!!.optString("title") else "Memuat…", onBack) {
        if (!ready) {
            SkeletonBlock(120.dp)
            SkeletonBlock(200.dp)
        } else {
            val sub = pg!!.optString("sub")
            if (sub.isNotBlank()) Text(sub, color = GM.Mute, fontSize = 13.sp)
            pg.optJSONArray("blocks").objs().forEachIndexed { i, b ->
                Box(Modifier.rise(i.coerceAtMost(6))) { GenBlock(vm, key, b) }
            }
        }
    }
}

private fun colorOf(name: String?): Color = when (name) {
    "rose" -> GM.Rose
    "green" -> GM.Green
    else -> GM.Brand
}

@Composable
private fun GenBlock(vm: AppViewModel, p: String, b: JSONObject) {
    when (b.optString("type")) {
        "stats" -> StatsBlock(b)
        "notice" -> Notice(b.optString("text"), GM.TileSlate)
        "buttons" -> ButtonsBlock(vm, p, b)
        "nav" -> NavBlock(vm, b)
        "form" -> GCard {
            SectionTitle(b.optString("title"))
            Spacer(Modifier.height(10.dp))
            FormFields(vm, p, b.optString("id"), 0, b.optJSONArray("fields").objs(), b.optString("button", "Simpan"))
        }
        "cards" -> CardsBlock(vm, p, b)
        "list" -> ListBlock(vm, p, b)
    }
}

@Composable
private fun StatsBlock(b: JSONObject) {
    GCard {
        b.optJSONArray("items").objs().chunked(2).forEach { row ->
            Row(Modifier.fillMaxWidth().padding(bottom = 10.dp), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                row.forEach { s ->
                    val lvl = s.optString("level")
                    val tile = when (lvl) {
                        "bad" -> GM.TileRose
                        "warn" -> GM.TileAmber
                        else -> GM.TileBlue
                    }
                    Column(Modifier.weight(1f).background(tile.first, RoundedCornerShape(16.dp)).padding(12.dp)) {
                        Text(s.optString("value"), fontSize = 17.sp, fontWeight = FontWeight.ExtraBold, color = tile.second)
                        Text(s.optString("label"), fontSize = 12.sp, color = GM.Ink2)
                    }
                }
                if (row.size == 1) Spacer(Modifier.weight(1f))
            }
        }
    }
}

@Composable
private fun ConfirmDlg(text: String, onYes: () -> Unit, onNo: () -> Unit) {
    AlertDialog(
        onDismissRequest = onNo,
        title = { Text("Konfirmasi", fontWeight = FontWeight.ExtraBold) },
        text = { Text(text) },
        confirmButton = { TextButton(onClick = onYes) { Text("Ya, lanjut", color = GM.Rose, fontWeight = FontWeight.Bold) } },
        dismissButton = { TextButton(onClick = onNo) { Text("Batal", color = GM.Mute) } },
    )
}

private fun pageAct(vm: AppViewModel, p: String, action: String, extra: JSONObject? = null, id: Int = 0, title: String = "Berhasil") {
    val body = JSONObject().put("p", p).put("action", action)
    if (id > 0) body.put("id", id)
    extra?.keys()?.forEach { k -> body.put(k, extra.get(k)) }
    vm.sact("page_act", body, listOf("page"), title)
}

@Composable
private fun ButtonsBlock(vm: AppViewModel, p: String, b: JSONObject) {
    var confirm by remember { mutableStateOf<JSONObject?>(null) }
    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        b.optJSONArray("items").objs().forEach { it ->
            GButton(it.optString("label"), enabled = !vm.busy, color = colorOf(it.optString("color"))) {
                if (it.optString("confirm").isNotBlank()) confirm = it else pageAct(vm, p, it.optString("action"), it.optJSONObject("extra"))
            }
        }
    }
    confirm?.let { c ->
        ConfirmDlg(c.optString("confirm"), { confirm = null; pageAct(vm, p, c.optString("action"), c.optJSONObject("extra")) }, { confirm = null })
    }
}

@Composable
private fun NavBlock(vm: AppViewModel, b: JSONObject) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        TextButton(onClick = { vm.panelNavigate(b.optString("prev")) }) { Text("‹ " + b.optString("prev"), color = GM.Brand) }
        Text(b.optString("label"), fontWeight = FontWeight.ExtraBold, color = GM.Ink, modifier = Modifier.weight(1f), textAlign = androidx.compose.ui.text.style.TextAlign.Center)
        TextButton(onClick = { vm.panelNavigate(b.optString("next")) }) { Text(b.optString("next") + " ›", color = GM.Brand) }
    }
}

/* ---------- Form ---------- */

@Composable
private fun FormFields(vm: AppViewModel, p: String, formId: String, id: Int, fields: List<JSONObject>, button: String, onDelete: (() -> Unit)? = null) {
    val vals = remember(fields.joinToString("|") { it.optString("key") + "=" + it.optString("value") }) {
        mutableStateMapOf<String, String>().apply {
            fields.forEach { f -> if (f.optString("type") != "header") put(f.optString("key"), f.optString("value")) }
        }
    }
    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
        fields.forEach { f ->
            val k = f.optString("key")
            val label = f.optString("label")
            when (f.optString("type")) {
                "header" -> Text(label, fontWeight = FontWeight.ExtraBold, color = GM.Brand, fontSize = 14.sp, modifier = Modifier.padding(top = 8.dp))
                "bool" -> Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                    Text(label, color = GM.Ink2, fontSize = 14.sp, modifier = Modifier.weight(1f))
                    Switch(checked = vals[k] == "1", onCheckedChange = { vals[k] = if (it) "1" else "0" })
                }
                "enum" -> Column {
                    Text(label, color = GM.Ink2, fontSize = 13.sp)
                    Spacer(Modifier.height(6.dp))
                    Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        f.optJSONArray("options").objs().forEach { o ->
                            ChoiceChip(o.optString("label"), vals[k] == o.optString("value")) { vals[k] = o.optString("value") }
                        }
                    }
                }
                "int", "number" -> GField(vals[k] ?: "", { v -> vals[k] = v.filter { c -> c.isDigit() || c == '-' }.take(12) }, label, keyboard = KeyboardType.Number)
                "lines", "text" -> GField(vals[k] ?: "", { v -> vals[k] = v }, label, multiline = true)
                "url" -> GField(vals[k] ?: "", { v -> vals[k] = v.take(300) }, label, keyboard = KeyboardType.Uri)
                else -> GField(vals[k] ?: "", { v -> vals[k] = v }, label)
            }
            val hint = f.optString("hint")
            if (hint.isNotBlank() && f.optString("type") != "header") Text(hint, color = GM.Mute, fontSize = 12.sp)
        }
        GButton(button, enabled = !vm.busy) {
            val values = JSONObject()
            vals.forEach { (kk, vv) -> values.put(kk, vv) }
            val body = JSONObject().put("p", p).put("action", "save").put("form", formId).put("values", values)
            if (id > 0) body.put("id", id)
            vm.sact("page_act", body, listOf("page"), "Tersimpan")
        }
        if (onDelete != null) {
            TextButton(onClick = onDelete, modifier = Modifier.fillMaxWidth()) { Text("Hapus", color = GM.Rose, fontWeight = FontWeight.Bold) }
        }
    }
}

/* ---------- Kartu (Promo / FAQ / Rules) ---------- */

@Composable
private fun CardsBlock(vm: AppViewModel, p: String, b: JSONObject) {
    val kind = b.optString("id")
    var openId by remember { mutableStateOf(-1) } // -1 tertutup, 0 = form baru, lainnya = id baris
    var confirmDel by remember { mutableStateOf<Int?>(null) }
    GCard {
        SectionTitle(b.optString("title"))
        Spacer(Modifier.height(10.dp))
        GButton(if (openId == 0) "Tutup form" else b.optString("new_title"), color = if (openId == 0) GM.Mute else GM.Brand) { openId = if (openId == 0) -1 else 0 }
        if (openId == 0) {
            Spacer(Modifier.height(12.dp))
            FormFields(vm, p, kind, 0, b.optJSONArray("new_fields").objs(), "Simpan")
        }
        val items = b.optJSONArray("items").objs()
        if (items.isEmpty()) {
            Spacer(Modifier.height(10.dp))
            EmptyState(Icons.Filled.Info, "Belum ada data.")
        }
        items.forEach { it ->
            val id = it.optInt("id")
            Spacer(Modifier.height(10.dp))
            Column(Modifier.fillMaxWidth().background(GM.Bg, RoundedCornerShape(16.dp)).padding(12.dp)) {
                Row(Modifier.fillMaxWidth().pressable { openId = if (openId == id) -1 else id }, verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(it.optString("title"), fontWeight = FontWeight.Bold, color = GM.Ink, maxLines = 2)
                        Text(it.optString("sub"), color = GM.Mute, fontSize = 12.sp)
                    }
                    Text(if (openId == id) "Tutup" else "Ubah", color = GM.Brand, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                }
                if (openId == id) {
                    Spacer(Modifier.height(10.dp))
                    FormFields(vm, p, kind, id, it.optJSONArray("fields").objs(), "Simpan perubahan", onDelete = { confirmDel = id })
                }
            }
        }
    }
    confirmDel?.let { id ->
        ConfirmDlg("Hapus data ini?", {
            confirmDel = null
            vm.sact("page_act", JSONObject().put("p", p).put("action", "delete").put("form", kind).put("id", id), listOf("page"), "Dihapus")
        }, { confirmDel = null })
    }
}

/* ---------- Daftar dengan aksi ---------- */

@Composable
private fun ListBlock(vm: AppViewModel, p: String, b: JSONObject) {
    var confirm by remember { mutableStateOf<Pair<JSONObject, Int>?>(null) }
    GCard {
        SectionTitle(b.optString("title"))
        val items = b.optJSONArray("items").objs()
        if (items.isEmpty()) {
            Spacer(Modifier.height(10.dp))
            EmptyState(Icons.Filled.Info, b.optString("empty", "Tidak ada data."))
        }
        items.forEach { it ->
            Spacer(Modifier.height(10.dp))
            Column(Modifier.fillMaxWidth().background(GM.Bg, RoundedCornerShape(16.dp)).padding(12.dp)) {
                Row(verticalAlignment = Alignment.Top) {
                    Column(Modifier.weight(1f)) {
                        Text(it.optString("title"), fontWeight = FontWeight.Bold, color = GM.Ink, fontSize = 14.sp)
                        Text(it.optString("sub"), color = GM.Mute, fontSize = 12.sp)
                    }
                    val right = it.optString("right")
                    if (right.isNotBlank()) Text(right, fontWeight = FontWeight.ExtraBold, color = GM.Ink2, fontSize = 13.sp)
                }
                Row {
                    it.optJSONArray("actions").objs().forEach { a ->
                        TextButton(onClick = {
                            if (a.optString("confirm").isNotBlank()) confirm = a to it.optInt("id")
                            else pageAct(vm, p, a.optString("action"), null, it.optInt("id"))
                        }) { Text(a.optString("label"), color = colorOf(a.optString("color")), fontWeight = FontWeight.Bold) }
                    }
                }
            }
        }
    }
    confirm?.let { (a, id) ->
        ConfirmDlg(a.optString("confirm"), { confirm = null; pageAct(vm, p, a.optString("action"), null, id) }, { confirm = null })
    }
}
