package com.glitchmods.glitchmail

import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Arrangement
import android.media.MediaPlayer
import android.net.Uri
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Send
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import coil.request.ImageRequest
import kotlinx.coroutines.delay
import org.json.JSONObject

/** Alamat penuh dari path relatif yang dikirim server (mis. "uploads/avatars/u1.jpg"). */
fun siteUrl(rel: String?): String? = if (rel.isNullOrBlank()) null else Config.BASE_URL + rel.trimStart('/')

/** Gambar yang butuh login (lampiran chat, bukti transfer). */
@Composable
fun AuthImage(vm: AppViewModel, url: String, modifier: Modifier = Modifier, contentScale: ContentScale = ContentScale.Fit) {
    val ctx = LocalContext.current
    AsyncImage(
        model = ImageRequest.Builder(ctx).data(url)
            .addHeader("X-Auth-Token", vm.authToken() ?: "")
            .addHeader("X-App-Version", BuildConfig.VERSION_CODE.toString()).crossfade(true).build(),
        contentDescription = null, contentScale = contentScale, modifier = modifier,
    )
}

@Composable
private fun AudioBubble(vm: AppViewModel, url: String, dur: Int, mine: Boolean) {
    val ctx = LocalContext.current
    var playing by remember { mutableStateOf(false) }
    var prepared by remember { mutableStateOf(false) }
    val player = remember { MediaPlayer() }
    DisposableEffect(Unit) { onDispose { try { player.release() } catch (e: Exception) { } } }
    val fg = if (mine) Color.White else GM.Brand
    Row(
        Modifier.pressable {
            try {
                if (playing) {
                    player.pause(); playing = false
                } else if (prepared) {
                    player.start(); playing = true
                } else {
                    player.reset()
                    player.setDataSource(ctx, Uri.parse(url), mapOf("X-Auth-Token" to (vm.authToken() ?: ""), "X-App-Version" to BuildConfig.VERSION_CODE.toString()))
                    player.setOnPreparedListener { it.start(); prepared = true; playing = true }
                    player.setOnCompletionListener { playing = false; prepared = false }
                    player.prepareAsync()
                }
            } catch (e: Exception) {
                Toast.makeText(ctx, "Pesan suara tidak bisa diputar.", Toast.LENGTH_SHORT).show()
            }
        },
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(if (playing) Icons.Filled.Pause else Icons.Filled.PlayArrow, null, tint = fg)
        Spacer(Modifier.width(6.dp))
        Text("Pesan suara · ${dur}s", color = fg, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
    }
}

@Composable
fun ChatBubble(vm: AppViewModel, m: JSONObject) {
    val who = m.optString("who")
    if (who == "sys") {
        Box(Modifier.fillMaxWidth().padding(vertical = 6.dp), contentAlignment = Alignment.Center) {
            Text(
                m.optString("body"), color = GM.Mute, fontSize = 11.sp, textAlign = TextAlign.Center,
                modifier = Modifier.clip(RoundedCornerShape(99.dp)).background(Color(0xFFE6EBF6)).padding(horizontal = 12.dp, vertical = 5.dp),
            )
        }
        return
    }
    val mine = who == "me"
    val kind = m.optString("kind")
    val shape = if (mine) RoundedCornerShape(18.dp, 18.dp, 4.dp, 18.dp) else RoundedCornerShape(18.dp, 18.dp, 18.dp, 4.dp)
    Row(
        Modifier.fillMaxWidth().padding(vertical = 3.dp),
        horizontalArrangement = if (mine) Arrangement.End else Arrangement.Start, verticalAlignment = Alignment.Bottom,
    ) {
        if (!mine) {
            Avatar(m.optString("name").ifBlank { m.optString("ini") }, siteUrl(m.optString("av")), 30.dp)
            Spacer(Modifier.width(8.dp))
        }
        Column(horizontalAlignment = if (mine) Alignment.End else Alignment.Start, modifier = Modifier.widthIn(max = 280.dp)) {
            val bg = if (mine) Modifier.background(GM.Grad, shape) else Modifier.background(GM.Card, shape)
            Box(Modifier.clip(shape).then(bg).padding(if (kind == "image") 4.dp else 12.dp)) {
                when (kind) {
                    "image" -> {
                        val u = siteUrl(m.optString("url"))
                        if (u != null) AuthImage(vm, u, Modifier.widthIn(max = 230.dp).heightIn(max = 280.dp).clip(RoundedCornerShape(14.dp)))
                    }
                    "audio" -> siteUrl(m.optString("url"))?.let { AudioBubble(vm, it, m.optInt("dur"), mine) }
                    else -> Text(m.optString("body"), color = if (mine) Color.White else GM.Ink, fontSize = 14.sp)
                }
            }
            Text(m.optString("t"), color = GM.Mute, fontSize = 10.sp, modifier = Modifier.padding(top = 2.dp, start = 4.dp, end = 4.dp))
        }
    }
}

@Composable
private fun ChatInput(enabled: Boolean, hint: String, onSend: (String) -> Unit, onImage: (Uri) -> Unit) {
    var text by remember { mutableStateOf("") }
    val pick = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri -> if (uri != null) onImage(uri) }
    Row(
        Modifier.fillMaxWidth().background(GM.Card).navigationBarsPadding().imePadding().padding(horizontal = 8.dp, vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        IconButton(onClick = { pick.launch("image/*") }, enabled = enabled) { Icon(Icons.Filled.Image, "Kirim foto", tint = if (enabled) GM.Brand else GM.Mute) }
        OutlinedTextField(
            value = text, onValueChange = { text = it.take(1000) }, enabled = enabled, modifier = Modifier.weight(1f),
            placeholder = { Text(hint, fontSize = 13.sp) }, maxLines = 4, shape = RoundedCornerShape(22.dp),
            keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
            colors = OutlinedTextFieldDefaults.colors(focusedBorderColor = GM.Brand, unfocusedBorderColor = GM.Line),
        )
        Spacer(Modifier.width(8.dp))
        val canSend = enabled && text.isNotBlank()
        Box(
            Modifier.size(46.dp).clip(CircleShape).background(if (canSend) GM.Grad else androidx.compose.ui.graphics.Brush.linearGradient(listOf(GM.Line, GM.Line)))
                .pressable { if (canSend) { onSend(text.trim()); text = "" } },
            contentAlignment = Alignment.Center,
        ) { Icon(Icons.Filled.Send, "Kirim", tint = Color.White) }
    }
}

@Composable
private fun ChatFrame(
    title: String, sub: String, avatarName: String, avatarUrl: String?, onBack: () -> Unit, menu: (@Composable () -> Unit)?,
    notice: String?, st: ChatState, vm: AppViewModel, inputEnabled: Boolean, hint: String,
    onSend: (String) -> Unit, onImage: (Uri) -> Unit,
    maintContent: (@Composable () -> Unit)? = null,
) {
    val listState = rememberLazyListState()
    LaunchedEffect(st.msgs.size) { if (st.msgs.isNotEmpty()) listState.animateScrollToItem(st.msgs.size - 1) }
    Column(Modifier.fillMaxSize().background(GM.Bg)) {
        Row(
            Modifier.fillMaxWidth().background(GM.Card).statusBarsPadding().padding(horizontal = 8.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, "Kembali") }
            Avatar(avatarName, avatarUrl, 40.dp)
            Spacer(Modifier.width(10.dp))
            Column(Modifier.weight(1f)) {
                Text(title, fontWeight = FontWeight.ExtraBold, color = GM.Ink, fontSize = 16.sp, maxLines = 1)
                Text(sub, color = GM.Mute, fontSize = 12.sp, maxLines = 1)
            }
            menu?.invoke()
        }
        if (maintContent != null) {
            // Maintenance: seperti website, isi chat dan kotak ketik disembunyikan, diganti panel + hitung mundur.
            Column(
                Modifier.weight(1f).fillMaxWidth().verticalScroll(rememberScrollState()).padding(14.dp),
                verticalArrangement = Arrangement.Center,
            ) { maintContent() }
        } else {
            if (notice != null) Box(Modifier.padding(12.dp)) { Notice(notice, GM.TileAmber) }
            LazyColumn(Modifier.weight(1f).fillMaxWidth(), state = listState, contentPadding = androidx.compose.foundation.layout.PaddingValues(12.dp)) {
                items(st.msgs, key = { it.optLong("id") }) { m -> ChatBubble(vm, m) }
            }
            ChatInput(inputEnabled, hint, onSend, onImage)
        }
    }
}

/* ---------- Live chat member ---------- */

@Composable
fun MemberChatScreen(vm: AppViewModel, onBack: () -> Unit) {
    val st = vm.memberChat
    var menu by remember { mutableStateOf(false) }
    var confirmEnd by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) {
        vm.chatPoll(false, true)
        while (true) {
            delay(2500)
            vm.chatPoll(false, true)
        }
    }
    val info = st.info
    val status = info?.optString("status") ?: ""
    val raw = st.raw
    val maint = raw?.optBoolean("maint") == true
    // Data maintenance dari server dipertahankan selama waktu selesainya sama, supaya hitung mundur tidak tersentak tiap polling.
    val mInfo = raw?.optJSONObject("maint_info")
    val mStable = remember(maint, mInfo?.optLong("until_ts", 0L), mInfo?.optString("title"), mInfo?.optString("message")) { mInfo }
    val sub = when {
        st.error != null -> "Tidak tersedia"
        status == "waiting" -> "Antrean ke-${info?.optInt("position")} · estimasi ${info?.optInt("est_min")} menit"
        status == "active" -> if (info?.optBoolean("typing") == true) "sedang mengetik…" else "Terhubung dengan ${info?.optString("staff_name")}"
        else -> (raw?.optInt("online") ?: 0).let { if (it > 0) "$it staf online" else "Tim support" }
    }
    val greeting = raw?.optString("greeting").orEmpty()
    ChatFrame(
        title = if (status == "active") (info?.optString("staff_name") ?: "Live Chat") else "Live Chat Support", sub = sub,
        avatarName = info?.optString("staff_name") ?: "S", avatarUrl = siteUrl(info?.optString("staff_av")),
        onBack = onBack,
        menu = if (status == "active" || status == "waiting") ({
            Box {
                IconButton(onClick = { menu = true }) { Icon(Icons.Filled.MoreVert, "Menu") }
                DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                    DropdownMenuItem(text = { Text("Akhiri chat") }, onClick = { menu = false; confirmEnd = true })
                }
            }
        }) else null,
        notice = st.error ?: if (maint) "Live chat sedang maintenance. Coba lagi nanti." else if (status.isEmpty() || status == "closed") greeting.ifBlank { "Tulis pesan untuk memulai chat dengan tim kami." } else null,
        st = st, vm = vm, inputEnabled = st.error == null && !maint, hint = "Tulis pesan…",
        onSend = { vm.chatSend(false, it) }, onImage = { vm.chatImage(false, it) },
        maintContent = if (maint) ({
            Box(Modifier.rise(0)) {
                if (mStable != null) MaintPanelJson(mStable)
                else MaintPanel("Live chat sedang maintenance", "Live chat sementara ditutup dan akan dibuka kembali segera.", null, 0L, false)
            }
        }) else null,
    )
    if (confirmEnd) {
        AlertDialog(
            onDismissRequest = { confirmEnd = false }, title = { Text("Akhiri chat?") },
            text = { Text("Riwayat chat ini akan dihapus dan percakapan baru mulai dari nol.") },
            confirmButton = { TextButton(onClick = { confirmEnd = false; vm.chatEnd() }) { Text("Akhiri", color = GM.Rose, fontWeight = FontWeight.Bold) } },
            dismissButton = { TextButton(onClick = { confirmEnd = false }) { Text("Batal") } },
        )
    }
}

/* ---------- Live chat staf ---------- */

@Composable
fun StaffInboxScreen(vm: AppViewModel, onBack: () -> Unit) {
    val d = vm.data["s_threads"]
    LaunchedEffect(Unit) {
        while (true) {
            delay(4000)
            vm.loadThreads()
        }
    }
    SubScaffold("Live Chat", onBack) {
        if (d == null) {
            SkeletonList(3, 80.dp)
        } else {
            Notice("${d.optInt("online")} staf online · maksimal ${d.optInt("max")} chat sekaligus per staf.", GM.TileBlue)
            val waiting = d.optJSONArray("waiting").objs()
            val mine = d.optJSONArray("mine").objs()
            val others = d.optJSONArray("others").objs()
            SectionTitle("Menunggu antrean (${waiting.size})")
            if (waiting.isEmpty()) GCard { EmptyState(Icons.Filled.Send, "Tidak ada antrean. Semua sudah ditangani.") }
            waiting.forEachIndexed { i, t -> ThreadRow(t, "Ambil", GM.Brand, Modifier.rise(i)) { vm.staffClaim(t.optInt("id"), true) } }
            SectionTitle("Chat saya (${mine.size})")
            if (mine.isEmpty()) GCard { EmptyState(Icons.Filled.Send, "Belum ada chat yang kamu tangani.") }
            mine.forEachIndexed { i, t -> ThreadRow(t, "Buka", GM.Green, Modifier.rise(i)) { vm.openChatRoom(t.optInt("id")) } }
            if (d.optBoolean("can_all")) {
                SectionTitle("Ditangani staf lain (${others.size})")
                others.forEachIndexed { i, t -> ThreadRow(t, "Ambil alih", GM.TileAmber.second, Modifier.rise(i)) { vm.staffClaim(t.optInt("id"), true) } }
            }
        }
    }
}

@Composable
private fun ThreadRow(t: JSONObject, action: String, color: Color, modifier: Modifier, onClick: () -> Unit) {
    GCard(modifier) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Avatar(t.optString("name"), siteUrl(t.optString("av")), 44.dp)
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(t.optString("name"), fontWeight = FontWeight.Bold, color = GM.Ink, maxLines = 1, modifier = Modifier.weight(1f, fill = false))
                    if (t.optInt("unread") > 0) {
                        Spacer(Modifier.width(6.dp))
                        Box(Modifier.clip(CircleShape).background(GM.Rose).padding(horizontal = 7.dp, vertical = 2.dp)) {
                            Text(t.optInt("unread").toString(), color = Color.White, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                }
                Text(t.optString("preview").ifBlank { t.optString("email") }, color = GM.Mute, fontSize = 12.sp, maxLines = 1)
                val staff = t.optString("staff_name")
                Text(
                    "sejak ${t.optString("since")}" + if (staff.isNotBlank() && t.optString("status") == "active") " · $staff" else "",
                    color = GM.Mute, fontSize = 11.sp,
                )
            }
            Box(Modifier.clip(RoundedCornerShape(12.dp)).background(color).pressable(onClick).padding(horizontal = 14.dp, vertical = 9.dp)) {
                Text(action, color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.sp)
            }
        }
    }
}

@Composable
fun StaffRoomScreen(vm: AppViewModel, onBack: () -> Unit) {
    val st = vm.staffChat
    var menu by remember { mutableStateOf(false) }
    var confirm by remember { mutableStateOf<String?>(null) }
    LaunchedEffect(vm.staffThreadId) {
        vm.chatPoll(true, true)
        while (true) {
            delay(2500)
            vm.chatPoll(true, true)
        }
    }
    val info = st.info
    val myId = vm.home?.optJSONObject("user")?.optInt("id") ?: -1
    val status = info?.optString("status") ?: ""
    val mine = info != null && status == "active" && !info.isNull("staff_id") && info.optInt("staff_id") == myId
    val sub = when {
        info == null -> "Memuat…"
        info.optBoolean("typing") -> "sedang mengetik…"
        status == "waiting" -> "Menunggu diambil · ${info.optString("email")}"
        else -> info.optString("email")
    }
    ChatFrame(
        title = info?.optString("name") ?: "Chat", sub = sub, avatarName = info?.optString("name") ?: "?", avatarUrl = siteUrl(info?.optString("av")),
        onBack = onBack,
        menu = {
            if (status == "waiting") {
                TextButton(onClick = { vm.staffClaim(vm.staffThreadId, false) }) { Text("Ambil", color = GM.Brand, fontWeight = FontWeight.Bold) }
            }
            Box {
                IconButton(onClick = { menu = true }) { Icon(Icons.Filled.MoreVert, "Menu") }
                DropdownMenu(expanded = menu, onDismissRequest = { menu = false }) {
                    DropdownMenuItem(text = { Text("Kembalikan ke antrean") }, onClick = { menu = false; confirm = "release" })
                    DropdownMenuItem(text = { Text("Akhiri chat") }, onClick = { menu = false; confirm = "close" })
                }
            }
        },
        notice = st.error ?: if (info != null && !mine && status != "waiting") "Chat ini ditangani staf lain." else if (status == "waiting") "Ambil chat ini dulu untuk membalas." else null,
        st = st, vm = vm, inputEnabled = st.error == null && mine, hint = if (mine) "Balas pesan…" else "Ambil chat dulu untuk membalas",
        onSend = { vm.chatSend(true, it) }, onImage = { vm.chatImage(true, it) },
    )
    confirm?.let { a ->
        AlertDialog(
            onDismissRequest = { confirm = null },
            title = { Text(if (a == "close") "Akhiri chat?" else "Kembalikan ke antrean?") },
            text = { Text(if (a == "close") "Semua pesan chat ini dihapus." else "Staf lain bisa mengambil chat ini.") },
            confirmButton = { TextButton(onClick = { confirm = null; vm.staffRoomAction(a) }) { Text("Ya", color = GM.Rose, fontWeight = FontWeight.Bold) } },
            dismissButton = { TextButton(onClick = { confirm = null }) { Text("Batal") } },
        )
    }
}
