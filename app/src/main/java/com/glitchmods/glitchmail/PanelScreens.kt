package com.glitchmods.glitchmail

import android.app.DatePickerDialog
import android.app.TimePickerDialog
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Checkbox
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/* =====================================================================================
 * Halaman panel (menu staf/owner) digambar NATIVE dari JSON server (api/panel.php).
 * Bukan WebView: semua teks, kolom, saklar, daftar, dan tombol memakai komponen Compose aplikasi.
 * Isi, aturan, dan izin diatur oleh server sehingga selalu sama dengan website.
 * ===================================================================================== */

/** Warna tile dari nama warna website (blue, green, rose, ...) atau nada status (ok, bad, warn). */
fun panelTone(t: String): Pair<Color, Color> = when (t) {
    "ok", "green" -> GM.TileGreen
    "bad", "rose", "danger" -> GM.TileRose
    "warn", "amber", "gold" -> GM.TileAmber
    "teal" -> GM.TileTeal
    "sky" -> GM.TileSky
    "violet" -> GM.TileViolet
    "indigo" -> GM.TileIndigo
    "slate", "off" -> GM.TileSlate
    else -> GM.TileBlue
}

/** Ikon Font Awesome website -> ikon Material. */
fun faIcon(n: String): ImageVector = when (n) {
    "clipboard-check" -> Icons.Filled.VerifiedUser
    "hand-holding-dollar", "money-bill-transfer" -> Icons.Filled.Payments
    "comments" -> Icons.Filled.Forum
    "shield-halved" -> Icons.Filled.Shield
    "tags", "tag" -> Icons.Filled.LocalOffer
    "ban" -> Icons.Filled.Block
    "gauge-high" -> Icons.Filled.Speed
    "paper-plane" -> Icons.Filled.Send
    "scale-balanced" -> Icons.Filled.Gavel
    "chart-line" -> Icons.Filled.ShowChart
    "user-shield" -> Icons.Filled.AdminPanelSettings
    "magnifying-glass-chart" -> Icons.Filled.Analytics
    "hard-drive", "database" -> Icons.Filled.Storage
    "server" -> Icons.Filled.Dns
    "trophy" -> Icons.Filled.EmojiEvents
    "circle-question" -> Icons.Filled.HelpOutline
    "gear", "screwdriver-wrench", "wrench" -> Icons.Filled.Build
    "circle-check", "check" -> Icons.Filled.CheckCircle
    "power-off", "right-from-bracket" -> Icons.Filled.PowerSettingsNew
    "layer-group" -> Icons.Filled.Layers
    "sliders" -> Icons.Filled.Tune
    "clock", "calendar-day", "clock-rotate-left" -> Icons.Filled.Schedule
    "envelope" -> Icons.Filled.Email
    "users" -> Icons.Filled.Group
    "user", "right-to-bracket" -> Icons.Filled.Person
    "download" -> Icons.Filled.FileDownload
    "eye" -> Icons.Filled.Visibility
    "bullhorn" -> Icons.Filled.Campaign
    "pen-to-square" -> Icons.Filled.Edit
    "note-sticky" -> Icons.Filled.StickyNote2
    "dice" -> Icons.Filled.Casino
    "laptop" -> Icons.Filled.Laptop
    "mobile-screen" -> Icons.Filled.PhoneAndroid
    "key" -> Icons.Filled.VpnKey
    "lock" -> Icons.Filled.Lock
    "unlock" -> Icons.Filled.LockOpen
    "rotate", "rotate-left" -> Icons.Filled.Refresh
    "trash" -> Icons.Filled.Delete
    "triangle-exclamation" -> Icons.Filled.Warning
    "bell" -> Icons.Filled.Notifications
    "wallet" -> Icons.Filled.AccountBalanceWallet
    "gift" -> Icons.Filled.CardGiftcard
    "folder", "folder-open" -> Icons.Filled.Folder
    "file", "file-csv", "file-excel" -> Icons.Filled.InsertDriveFile
    "list-check" -> Icons.Filled.Checklist
    "chart-pie" -> Icons.Filled.PieChart
    "broom", "compress" -> Icons.Filled.CleaningServices
    "medal" -> Icons.Filled.MilitaryTech
    "bullseye" -> Icons.Filled.TrackChanges
    "wand-magic-sparkles" -> Icons.Filled.AutoFixHigh
    "calculator" -> Icons.Filled.Calculate
    "plus" -> Icons.Filled.Add
    "crown" -> Icons.Filled.Star
    "comments-dollar", "forum" -> Icons.Filled.Forum
    "circle-xmark" -> Icons.Filled.Cancel
    "sliders-h" -> Icons.Filled.Tune
    "arrow-up" -> Icons.Filled.ArrowUpward
    else -> Icons.Filled.Info
}

private fun toneColor(t: String): Color = when (t) {
    "danger", "bad" -> GM.Rose
    "ok" -> GM.Green
    else -> GM.Brand
}

private fun Context.toast(m: String) = Toast.makeText(this, m, Toast.LENGTH_SHORT).show()

/** Tombol kecil di baris daftar. */
@Composable
private fun PBtn(text: String, tone: String, onClick: () -> Unit) {
    val c = when (tone) {
        "danger" -> GM.Rose
        "ok" -> GM.Green
        "primary" -> GM.Brand
        else -> GM.Ink2
    }
    val filled = tone == "danger" || tone == "ok" || tone == "primary"
    Box(
        Modifier.clip(RoundedCornerShape(12.dp)).background(if (filled) c else GM.Line)
            .pressable(onClick).padding(horizontal = 14.dp, vertical = 9.dp),
    ) { Text(text, color = if (filled) Color.White else GM.Ink, fontWeight = FontWeight.Bold, fontSize = 12.sp) }
}

@Composable
private fun PillTag(text: String, tone: String) {
    val c = panelTone(tone)
    Box(Modifier.clip(RoundedCornerShape(99.dp)).background(c.first).padding(horizontal = 10.dp, vertical = 4.dp)) {
        Text(text, color = c.second, fontSize = 11.sp, fontWeight = FontWeight.Bold)
    }
}

/* ---------- Layar ---------- */

@Composable
fun PanelScreen(vm: AppViewModel, onBack: () -> Unit) {
    val ref = vm.panelStack.lastOrNull()
    if (ref == null) {
        SubScaffold("Panel", onBack) { SkeletonBlock(120.dp) }
        return
    }
    val st = vm.panelStore(ref)
    val d = vm.data[st]
    val err = vm.panelErr[st]
    val page = d?.optJSONObject("page")
    var confirm by remember { mutableStateOf<Pair<String, () -> Unit>?>(null) }
    val ask: (String, () -> Unit) -> Unit = { m, a -> if (m.isBlank()) a() else confirm = m to a }
    SubScaffold(page?.optString("title").orEmpty().ifBlank { "Panel" }, onBack) {
        if (page == null) {
            if (err != null) {
                Notice(err, GM.TileRose)
                GButton("Coba lagi") { vm.loadPanel(ref) }
            } else {
                SkeletonBlock(110.dp)
                SkeletonBlock(220.dp)
            }
        } else {
            val sub = page.optString("subtitle")
            if (sub.isNotBlank()) Text(sub, color = GM.Mute, fontSize = 13.sp)
            page.optJSONArray("blocks").objs().forEachIndexed { i, b -> PanelBlock(vm, ref, b, d, i, ask) }
        }
    }
    confirm?.let { (m, a) ->
        AlertDialog(
            onDismissRequest = { confirm = null },
            title = { Text("Konfirmasi", fontWeight = FontWeight.ExtraBold) },
            text = { Text(m) },
            confirmButton = { TextButton(onClick = { confirm = null; a() }) { Text("Lanjutkan", color = GM.Rose, fontWeight = FontWeight.Bold) } },
            dismissButton = { TextButton(onClick = { confirm = null }) { Text("Batal") } },
        )
    }
}

@Composable
private fun PanelBlock(vm: AppViewModel, ref: PanelRef, b: JSONObject, ver: Any?, idx: Int, ask: (String, () -> Unit) -> Unit) {
    val ctx = LocalContext.current
    when (b.optString("t")) {
        "status" -> GCard {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Tile(faIcon(b.optString("icon")), panelTone(b.optString("tone")))
                Spacer(Modifier.width(12.dp))
                Column(Modifier.weight(1f)) {
                    if (b.optString("label").isNotBlank()) Text(b.optString("label"), color = GM.Mute, fontSize = 11.sp)
                    Text(b.optString("title"), fontWeight = FontWeight.ExtraBold, fontSize = 17.sp, color = GM.Ink)
                }
                if (b.optString("pill").isNotBlank()) PillTag(b.optString("pill"), b.optString("tone"))
            }
            if (b.optString("text").isNotBlank()) {
                Spacer(Modifier.height(8.dp))
                Text(b.optString("text"), color = GM.Mute, fontSize = 12.sp)
            }
        }
        "text" -> when (b.optString("tone")) {
            "warn" -> Notice(b.optString("text"), GM.TileAmber, Icons.Filled.Warning)
            "notice" -> Notice(b.optString("text"), GM.TileBlue)
            "body" -> Text(b.optString("text"), color = GM.Ink2, fontSize = 13.sp)
            "muted" -> Text(b.optString("text"), color = GM.Mute, fontSize = 13.sp)
            else -> Text(b.optString("text"), color = GM.Mute, fontSize = 11.5.sp)
        }
        "head" -> Row(verticalAlignment = Alignment.CenterVertically) {
            if (b.optString("icon").isNotBlank()) {
                Icon(faIcon(b.optString("icon")), null, tint = GM.Brand, modifier = Modifier.size(20.dp))
                Spacer(Modifier.width(8.dp))
            }
            SectionTitle(b.optString("title"))
        }
        "stats" -> PStats(vm, b)
        "bar" -> GCard {
            Row {
                Text(b.optString("label"), color = GM.Ink, fontWeight = FontWeight.Bold, fontSize = 14.sp, modifier = Modifier.weight(1f))
                Text(b.optString("text"), color = GM.Mute, fontSize = 13.sp)
            }
            Spacer(Modifier.height(8.dp))
            val tone = b.optString("tone")
            val brush = when (tone) {
                "bad" -> Brush.linearGradient(listOf(GM.Rose, GM.Rose))
                "warn" -> Brush.linearGradient(listOf(Color(0xFFE08A00), Color(0xFFE08A00)))
                else -> GM.Grad
            }
            AnimBar(b.optInt("pct") / 100f, brush = brush)
        }
        "chips" -> Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            b.optJSONArray("options").objs().forEach { o ->
                ChoiceChip(o.optString("label"), o.optBoolean("on")) { if (!o.optBoolean("on")) vm.panelNavigate(o.optString("q")) }
            }
        }
        "button" -> {
            val tone = b.optString("tone")
            val act = { ask(b.optString("confirm")) { vm.panelAct(ref, b.optString("do"), b.optJSONObject("params") ?: JSONObject()) } }
            if (tone == "ghost") GhostBtn(b.optString("label"), act) else GButton(b.optString("label"), color = toneColor(tone)) { act() }
        }
        "download" -> {
            val params = HashMap<String, String>()
            b.optJSONObject("params")?.let { p -> p.keys().forEach { k -> params[k] = p.optString(k) } }
            val act = { vm.panelDownload(ref, b.optString("kind"), params) }
            if (b.optString("tone") == "ghost") GhostBtn(b.optString("label"), act) else GButton(b.optString("label")) { act() }
        }
        "link" -> GhostBtn(b.optString("label")) {
            try {
                ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(b.optString("url"))).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            } catch (e: Exception) {
                ctx.toast("Tidak ada aplikasi authenticator yang bisa membukanya. Salin kuncinya.")
            }
        }
        "copy" -> PCopy(b.optString("label"), b.optString("value"))
        "list" -> PList(vm, ref, b, ver, idx, ask)
        "form" -> PForm(vm, ref, b, ver, "f$idx", ask, bare = false)
        "upload" -> PUpload(vm, b)
        else -> {}
    }
}

@Composable
private fun GhostBtn(text: String, onClick: () -> Unit) {
    OutlinedButton(
        onClick = onClick, modifier = Modifier.fillMaxWidth().height(50.dp), shape = RoundedCornerShape(16.dp),
        border = BorderStroke(1.dp, GM.Line),
    ) { Text(text, color = GM.Ink, fontWeight = FontWeight.Bold) }
}

@Composable
private fun PStats(vm: AppViewModel, b: JSONObject) {
    val items = b.optJSONArray("items").objs()
    items.chunked(2).forEach { row ->
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            row.forEach { s ->
                val tone = s.optString("tone")
                val c = when (tone) {
                    "bad" -> GM.TileRose
                    "warn" -> GM.TileAmber
                    "ok" -> GM.TileGreen
                    else -> null
                }
                val go = s.optString("go")
                Column(
                    Modifier.weight(1f).clip(RoundedCornerShape(18.dp)).background(c?.first ?: GM.Card)
                        .border(1.dp, c?.second ?: GM.Line, RoundedCornerShape(18.dp))
                        .then(if (go.isNotBlank()) Modifier.pressable { vm.openMenu(go) } else Modifier).padding(14.dp),
                ) {
                    Text(s.optString("label"), color = GM.Mute, fontSize = 11.sp)
                    Spacer(Modifier.height(4.dp))
                    Text(s.optString("value"), color = c?.second ?: GM.Ink, fontWeight = FontWeight.ExtraBold, fontSize = 16.sp)
                }
            }
            if (row.size == 1) Spacer(Modifier.weight(1f))
        }
    }
}

@Composable
private fun PCopy(label: String, value: String) {
    val clip = LocalClipboardManager.current
    val ctx = LocalContext.current
    Column(Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).background(GM.Card).border(1.dp, GM.Line, RoundedCornerShape(16.dp)).padding(12.dp)) {
        if (label.isNotBlank()) Text(label, color = GM.Mute, fontSize = 11.sp)
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(value, fontFamily = FontFamily.Monospace, fontSize = 13.sp, color = GM.Ink, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
            IconButton(onClick = { clip.setText(AnnotatedString(value)); ctx.toast("Disalin.") }) { Icon(Icons.Filled.ContentCopy, "Salin", tint = GM.Mute) }
        }
    }
}

/* ---------- Daftar ---------- */

@Composable
private fun PList(vm: AppViewModel, ref: PanelRef, b: JSONObject, ver: Any?, idx: Int, ask: (String, () -> Unit) -> Unit) {
    val items = b.optJSONArray("items").objs()
    GCard {
        if (b.optString("title").isNotBlank()) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                if (b.optString("icon").isNotBlank()) {
                    Icon(faIcon(b.optString("icon")), null, tint = GM.Brand, modifier = Modifier.size(20.dp))
                    Spacer(Modifier.width(8.dp))
                }
                SectionTitle(b.optString("title"))
            }
            Spacer(Modifier.height(10.dp))
        }
        if (items.isEmpty() && b.optString("empty").isNotBlank()) EmptyState(faIcon(b.optString("icon")), b.optString("empty"))
        items.forEachIndexed { i, it ->
            if (i > 0) Box(Modifier.fillMaxWidth().height(1.dp).background(GM.Line))
            PListItem(vm, ref, it, ver, "l$idx-$i", ask)
        }
    }
}

@Composable
private fun PListItem(vm: AppViewModel, ref: PanelRef, it: JSONObject, ver: Any?, key: String, ask: (String, () -> Unit) -> Unit) {
    val edit = it.optJSONObject("edit")
    var open by remember(ver, key) { mutableStateOf(false) }
    val pill = it.optJSONArray("pill")
    val actions = it.optJSONArray("actions").objs()
    val dl = it.optJSONObject("dl")
    Column(Modifier.fillMaxWidth().padding(vertical = 10.dp)) {
        Row(
            Modifier.fillMaxWidth().then(if (edit != null) Modifier.clickable { open = !open } else Modifier),
            verticalAlignment = Alignment.Top,
        ) {
            Tile(faIcon(it.optString("icon")), panelTone(it.optString("tone")), 40.dp)
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(it.optString("title"), fontWeight = FontWeight.Bold, fontSize = 14.sp, color = GM.Ink)
                if (it.optString("sub").isNotBlank()) Text(it.optString("sub"), color = GM.Mute, fontSize = 12.sp)
            }
            if (pill != null && pill.length() >= 2) {
                Spacer(Modifier.width(8.dp))
                PillTag(pill.optString(0), pill.optString(1))
            }
            if (edit != null) Icon(if (open) Icons.Filled.ExpandLess else Icons.Filled.ExpandMore, null, tint = GM.Mute)
        }
        if (actions.isNotEmpty() || dl != null) {
            Spacer(Modifier.height(8.dp))
            Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                actions.forEach { a ->
                    PBtn(a.optString("label"), a.optString("tone")) {
                        ask(a.optString("confirm")) { vm.panelAct(ref, a.optString("do"), a.optJSONObject("params") ?: JSONObject()) }
                    }
                }
                if (dl != null) {
                    val params = HashMap<String, String>()
                    dl.optJSONObject("params")?.let { p -> p.keys().forEach { k -> params[k] = p.optString(k) } }
                    PBtn(dl.optString("label").ifBlank { "Unduh" }, "primary") { vm.panelDownload(ref, dl.optString("kind"), params) }
                }
            }
        }
        if (open && edit != null) {
            Spacer(Modifier.height(12.dp))
            PForm(vm, ref, edit, ver, "$key-edit", ask, bare = true)
        }
    }
}

/* ---------- Formulir ---------- */

@Composable
private fun PForm(vm: AppViewModel, ref: PanelRef, b: JSONObject, ver: Any?, key: String, ask: (String, () -> Unit) -> Unit, bare: Boolean) {
    val ctx = LocalContext.current
    val fields = remember(ver, key) { b.optJSONArray("fields").objs() }
    val values = remember(ver, key) {
        mutableStateMapOf<String, String>().also { m -> fields.forEach { f -> if (f.optString("type") != "heading") m[f.optString("k")] = f.optString("value") } }
    }

    fun body(extra: JSONObject?): JSONObject {
        val o = JSONObject()
        values.forEach { (k, v) -> o.put(k, v) }
        b.optJSONObject("params")?.let { p -> p.keys().forEach { k -> o.put(k, p.opt(k)) } }
        extra?.let { p -> p.keys().forEach { k -> o.put(k, p.opt(k)) } }
        return o
    }

    fun valid(): Boolean {
        for (f in fields) {
            if (f.optBoolean("required") && f.optString("type") != "switch" && (values[f.optString("k")] ?: "").isBlank()) {
                ctx.toast("Isi dulu: " + f.optString("label"))
                return false
            }
        }
        return true
    }

    val content: @Composable () -> Unit = {
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            if (!bare && b.optString("title").isNotBlank()) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    if (b.optString("icon").isNotBlank()) {
                        Icon(faIcon(b.optString("icon")), null, tint = GM.Brand, modifier = Modifier.size(20.dp))
                        Spacer(Modifier.width(8.dp))
                    }
                    SectionTitle(b.optString("title"))
                    val pill = b.optJSONArray("pill")
                    if (pill != null && pill.length() >= 2) {
                        Spacer(Modifier.weight(1f))
                        PillTag(pill.optString(0), pill.optString(1))
                    }
                }
            }
            if (b.optString("intro").isNotBlank()) Text(b.optString("intro"), color = GM.Mute, fontSize = 11.5.sp)
            var i = 0
            while (i < fields.size) {
                val f = fields[i]
                val nxt = fields.getOrNull(i + 1)
                if (f.optBoolean("half") && nxt != null && nxt.optBoolean("half")) {
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        Column(Modifier.weight(1f)) { PField(f, values) }
                        Column(Modifier.weight(1f)) { PField(nxt, values) }
                    }
                    i += 2
                } else {
                    PField(f, values)
                    i += 1
                }
            }
            val tone = b.optString("tone")
            val submitAct = { ask(b.optString("confirm")) { if (valid()) vm.panelAct(ref, b.optString("do"), body(null)) } }
            if (b.optString("submit").isNotBlank()) {
                if (tone == "ghost") GhostBtn(b.optString("submit")) { submitAct() } else GButton(b.optString("submit"), color = toneColor(tone)) { submitAct() }
            }
            val sec = b.optJSONArray("secondary") ?: JSONArray()
            for (j in 0 until sec.length()) {
                val s = sec.optJSONArray(j) ?: continue
                val label = s.optString(0)
                val doName = s.optString(1)
                val extra = s.optJSONObject(2)
                val st = s.optString(3)
                val conf = s.optString(4)
                val skip = s.optBoolean(5)
                val click = {
                    if (doName.startsWith("dl:")) {
                        val q = HashMap<String, String>()
                        values.forEach { (k, v) -> if (v.isNotBlank()) q[k] = v }
                        b.optJSONObject("params")?.let { p -> p.keys().forEach { k -> q[k] = p.optString(k) } }
                        extra?.let { p -> p.keys().forEach { k -> q[k] = p.optString(k) } }
                        vm.panelDownload(ref, doName.removePrefix("dl:"), q)
                    } else {
                        ask(conf) { if (skip || valid()) vm.panelAct(ref, doName, body(extra)) }
                    }
                }
                if (st == "ghost") GhostBtn(label) { click() } else GButton(label, color = toneColor(st)) { click() }
            }
            if (b.optString("outro").isNotBlank()) Text(b.optString("outro"), color = GM.Mute, fontSize = 11.5.sp)
        }
    }
    if (bare) content() else GCard { content() }
}

private fun parseDt(s: String): IntArray {
    val m = Regex("^(\\d{4})-(\\d{2})-(\\d{2})(?:T(\\d{2}):(\\d{2}))?").find(s)
    val c = Calendar.getInstance()
    return if (m == null) intArrayOf(c.get(Calendar.YEAR), c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH), c.get(Calendar.HOUR_OF_DAY), c.get(Calendar.MINUTE))
    else intArrayOf(
        m.groupValues[1].toInt(), m.groupValues[2].toInt(), m.groupValues[3].toInt(),
        m.groupValues[4].ifBlank { "0" }.toInt(), m.groupValues[5].ifBlank { "0" }.toInt(),
    )
}

private fun pickDateTime(ctx: Context, current: String, withTime: Boolean, onDone: (String) -> Unit) {
    val p = parseDt(current)
    DatePickerDialog(ctx, { _, y, m, d ->
        if (!withTime) {
            onDone(String.format("%04d-%02d-%02d", y, m + 1, d))
        } else {
            TimePickerDialog(ctx, { _, h, mi -> onDone(String.format("%04d-%02d-%02dT%02d:%02d", y, m + 1, d, h, mi)) }, p[3], p[4], true).show()
        }
    }, p[0], p[1] - 1, p[2]).show()
}

private fun plusMinutes(n: Int): String {
    val c = Calendar.getInstance()
    c.add(Calendar.MINUTE, n)
    return String.format(
        "%04d-%02d-%02dT%02d:%02d",
        c.get(Calendar.YEAR), c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH), c.get(Calendar.HOUR_OF_DAY), c.get(Calendar.MINUTE),
    )
}

@Composable
private fun PField(f: JSONObject, values: MutableMap<String, String>) {
    val ctx = LocalContext.current
    val k = f.optString("k")
    val type = f.optString("type")
    val label = f.optString("label")
    val hint = f.optString("hint")
    val v = values[k] ?: ""
    val max = f.optInt("max", 0)
    fun set(x: String) { values[k] = if (max > 0) x.take(max) else x }
    when (type) {
        "heading" -> {
            Spacer(Modifier.height(8.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                if (f.optString("icon").isNotBlank()) {
                    Icon(faIcon(f.optString("icon")), null, tint = GM.Brand, modifier = Modifier.size(18.dp))
                    Spacer(Modifier.width(8.dp))
                }
                SectionTitle(label)
            }
        }
        "switch" -> Row(Modifier.fillMaxWidth().clickable { values[k] = if (v == "1") "0" else "1" }, verticalAlignment = Alignment.CenterVertically) {
            Switch(checked = v == "1", onCheckedChange = { values[k] = if (it) "1" else "0" })
            Spacer(Modifier.width(10.dp))
            Column {
                Text(label, color = GM.Ink, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                if (hint.isNotBlank()) Text(hint, color = GM.Mute, fontSize = 11.sp)
            }
        }
        "select", "chips" -> {
            val opts = f.optJSONArray("options") ?: JSONArray()
            val list = (0 until opts.length()).mapNotNull { opts.optJSONArray(it) }
            if (list.size <= 4) {
                if (label.isNotBlank()) Text(label, color = GM.Ink2, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
                list.forEach { o ->
                    Row(Modifier.fillMaxWidth().clickable { values[k] = o.optString(0) }, verticalAlignment = Alignment.CenterVertically) {
                        RadioButton(selected = v == o.optString(0), onClick = { values[k] = o.optString(0) })
                        Text(o.optString(1), color = GM.Ink, fontSize = 13.sp)
                    }
                }
            } else {
                var open by remember { mutableStateOf(false) }
                val cur = list.firstOrNull { it.optString(0) == v }?.optString(1) ?: v
                Column {
                    Text(label, color = GM.Ink2, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
                    Spacer(Modifier.height(4.dp))
                    Box {
                        Row(
                            Modifier.fillMaxWidth().clip(RoundedCornerShape(16.dp)).border(1.dp, GM.Line, RoundedCornerShape(16.dp))
                                .clickable { open = true }.padding(horizontal = 16.dp, vertical = 14.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            Text(cur, color = GM.Ink, modifier = Modifier.weight(1f))
                            Icon(Icons.Filled.ExpandMore, null, tint = GM.Mute)
                        }
                        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
                            list.forEach { o -> DropdownMenuItem(text = { Text(o.optString(1)) }, onClick = { values[k] = o.optString(0); open = false }) }
                        }
                    }
                }
            }
        }
        "multi" -> {
            val opts = f.optJSONArray("options") ?: JSONArray()
            val list = (0 until opts.length()).mapNotNull { opts.optJSONArray(it) }
            val chosen = v.split(',').filter { it.isNotBlank() }.toSet()
            Text(label, color = GM.Ink, fontWeight = FontWeight.ExtraBold, fontSize = 14.sp)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                PBtn("Pilih semua", "ghost") { values[k] = list.joinToString(",") { it.optString(0) } }
                PBtn("Kosongkan", "ghost") { values[k] = "" }
            }
            list.forEach { o ->
                val on = o.optString(0) in chosen
                Row(
                    Modifier.fillMaxWidth().clickable {
                        val n = if (on) chosen - o.optString(0) else chosen + o.optString(0)
                        values[k] = list.map { it.optString(0) }.filter { it in n }.joinToString(",")
                    },
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Checkbox(checked = on, onCheckedChange = null)
                    Spacer(Modifier.width(8.dp))
                    Text(o.optString(1), color = GM.Ink, fontSize = 13.sp)
                }
            }
        }
        "copy" -> PCopy(label, v)
        "datetime", "date" -> {
            val withTime = type == "datetime"
            GField(
                v, { set(it) }, label + if (withTime) " (AAAA-BB-HHTJJ:MM)" else " (AAAA-BB-HH)",
                icon = Icons.Filled.Schedule,
                trailing = { IconButton(onClick = { pickDateTime(ctx, v, withTime) { values[k] = it } }) { Icon(Icons.Filled.Edit, "Pilih tanggal", tint = GM.Brand) } },
            )
            if (withTime && f.optBoolean("presets")) {
                Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    listOf("+30 menit" to 30, "+1 jam" to 60, "+3 jam" to 180, "+24 jam" to 1440).forEach { (l, n) -> PBtn(l, "ghost") { values[k] = plusMinutes(n) } }
                    PBtn("Kosongkan", "ghost") { values[k] = "" }
                }
            }
        }
        "textarea" -> GField(v, { set(it) }, label, multiline = true)
        "number", "code" -> GField(v, { set(it) }, label, keyboard = KeyboardType.Number)
        "password" -> GField(v, { set(it) }, label, visual = PasswordVisualTransformation(), keyboard = KeyboardType.Password)
        else -> GField(v, { set(it) }, label)
    }
    if (hint.isNotBlank() && type != "switch") Text(hint, color = GM.Mute, fontSize = 11.sp)
    val ph = f.optString("placeholder")
    if (ph.isNotBlank() && v.isBlank() && (type == "password" || type == "text" || type == "textarea")) Text(ph, color = GM.Mute, fontSize = 11.sp)
}

/* ---------- Unggah file (buka backup .gmb) ---------- */

@Composable
private fun PUpload(vm: AppViewModel, b: JSONObject) {
    var pw by remember { mutableStateOf("") }
    val ctx = LocalContext.current
    val pick = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri -> if (uri != null) vm.panelDecrypt(uri, pw) }
    GCard {
        SectionTitle(b.optString("label"))
        Spacer(Modifier.height(10.dp))
        GField(pw, { pw = it }, b.optString("passLabel").ifBlank { "Password" }, visual = PasswordVisualTransformation(), keyboard = KeyboardType.Password)
        Spacer(Modifier.height(10.dp))
        GhostBtn("Pilih file .gmb lalu buka") {
            if (pw.isBlank()) ctx.toast("Isi password enkripsi dulu.") else pick.launch("*/*")
        }
    }
}
