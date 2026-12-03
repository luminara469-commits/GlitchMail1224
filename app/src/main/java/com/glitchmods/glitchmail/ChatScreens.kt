package com.glitchmods.glitchmail

import android.Manifest
import android.content.pm.PackageManager
import android.media.MediaPlayer
import android.net.Uri
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.Crossfade
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.StartOffset
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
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
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Done
import androidx.compose.material.icons.filled.DoneAll
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.MoreVert
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Send
import androidx.compose.material.icons.filled.SupportAgent
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.core.content.ContextCompat
import coil.compose.AsyncImage
import coil.request.ImageRequest
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale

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

/* ---------- Util tampilan chat ---------- */

private fun fmtMs(ms: Long): String {
    val s = (ms / 1000).coerceAtLeast(0)
    return "${s / 60}:${(s % 60).toString().padStart(2, '0')}"
}

/** "2026-12-04" menjadi "Hari ini" / "Kemarin" / "4 Desember 2026". */
private fun dayLabel(d: String): String {
    if (d.length < 10) return ""
    val key = d.take(10)
    val f = java.text.SimpleDateFormat("yyyy-MM-dd", Locale.US)
    val c = Calendar.getInstance()
    val today = f.format(c.time)
    c.add(Calendar.DAY_OF_YEAR, -1)
    val yesterday = f.format(c.time)
    return when (key) {
        today -> "Hari ini"
        yesterday -> "Kemarin"
        else -> try {
            java.text.SimpleDateFormat("d MMMM yyyy", Locale("id", "ID")).format(f.parse(key)!!)
        } catch (e: Exception) {
            key
        }
    }
}

private fun sameSender(a: JSONObject, b: JSONObject): Boolean =
    b.optString("who") != "sys" && a.optString("who") == b.optString("who") &&
        a.optString("name") == b.optString("name") && a.optString("d") == b.optString("d")

private val chatFieldBg: Color get() = if (GM.dark) GM.Soft else Color(0xFFF1F4FB)

/* ---------- Pesan suara (VN) ---------- */

/** Hanya satu VN yang diputar pada satu waktu: memutar yang baru menghentikan yang lama. */
private object VoicePlayback {
    var stopCurrent: (() -> Unit)? = null
}

private class PlayerBox {
    var mp: MediaPlayer? = null
}

private fun applySpeed(mp: MediaPlayer, s: Float) {
    try {
        mp.playbackParams = mp.playbackParams.setSpeed(s)
    } catch (e: Exception) {
        // Perangkat tidak mendukung ubah kecepatan: abaikan.
    }
}

/** Gelombang suara. Server tidak menyimpan bentuk gelombang, jadi dibuat acak tetap dari id pesan (selalu sama untuk pesan yang sama). */
@Composable
private fun Waveform(seed: Long, progress: Float, played: Color, rest: Color, modifier: Modifier, onSeek: (Float) -> Unit) {
    val bars = 30
    val heights = remember(seed) {
        val r = java.util.Random(seed * 7919L + 17L)
        var prev = 0.5f
        FloatArray(bars) {
            prev = (prev * 0.45f + r.nextFloat() * 0.55f).coerceIn(0.18f, 1f)
            prev
        }
    }
    Canvas(
        modifier.pointerInput(Unit) { detectTapGestures { o -> onSeek((o.x / size.width).coerceIn(0f, 1f)) } },
    ) {
        val gap = 3.dp.toPx()
        val w = (size.width - gap * (bars - 1)) / bars
        for (i in 0 until bars) {
            val h = size.height * heights[i]
            drawRoundRect(
                color = if ((i + 0.5f) / bars <= progress) played else rest,
                topLeft = Offset(i * (w + gap), (size.height - h) / 2f),
                size = Size(w, h),
                cornerRadius = CornerRadius(w / 2f, w / 2f),
            )
        }
    }
}

@Composable
private fun AudioBubble(vm: AppViewModel, msgId: Long, dur: Int, mine: Boolean, meta: @Composable () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    val box = remember { PlayerBox() }
    var playing by remember { mutableStateOf(false) }
    var loading by remember { mutableStateOf(false) }
    var ready by remember { mutableStateOf(false) }
    var pos by remember { mutableStateOf(0) }
    var total by remember { mutableStateOf(dur.coerceAtLeast(1) * 1000) }
    var speed by remember { mutableStateOf(1f) }

    val stopSelf: () -> Unit = remember {
        {
            try { box.mp?.pause() } catch (e: Exception) { }
            playing = false
        }
    }
    DisposableEffect(Unit) {
        onDispose {
            if (VoicePlayback.stopCurrent === stopSelf) VoicePlayback.stopCurrent = null
            try { box.mp?.release() } catch (e: Exception) { }
            box.mp = null
        }
    }
    LaunchedEffect(playing) {
        while (playing) {
            try { pos = box.mp?.currentPosition ?: 0 } catch (e: Exception) { }
            delay(80)
        }
    }

    fun begin(mp: MediaPlayer) {
        if (VoicePlayback.stopCurrent !== stopSelf) VoicePlayback.stopCurrent?.invoke()
        VoicePlayback.stopCurrent = stopSelf
        try {
            if (pos >= total - 150) { mp.seekTo(0); pos = 0 }
            mp.start()
            applySpeed(mp, speed)
            playing = true
        } catch (e: Exception) {
            Toast.makeText(ctx, "Pesan suara tidak bisa diputar.", Toast.LENGTH_SHORT).show()
        }
    }

    fun toggle() {
        val mp = box.mp
        if (mp != null && ready) {
            if (playing) {
                try { mp.pause() } catch (e: Exception) { }
                playing = false
            } else begin(mp)
            return
        }
        if (loading) return
        loading = true
        scope.launch {
            val f = vm.chatAudioFile(msgId)
            if (f == null) {
                loading = false
                Toast.makeText(ctx, "Pesan suara tidak bisa diunduh.", Toast.LENGTH_SHORT).show()
                return@launch
            }
            try {
                val p = MediaPlayer()
                box.mp = p
                p.setDataSource(f.absolutePath)
                p.setOnCompletionListener { playing = false; pos = 0; try { it.seekTo(0) } catch (e: Exception) { } }
                p.setOnErrorListener { _, _, _ ->
                    playing = false; loading = false; ready = false
                    Toast.makeText(ctx, "Pesan suara tidak bisa diputar.", Toast.LENGTH_SHORT).show()
                    true
                }
                p.setOnPreparedListener { pl ->
                    if (pl.duration > 0) total = pl.duration
                    ready = true
                    loading = false
                    begin(pl)
                }
                p.prepareAsync()
            } catch (e: Exception) {
                loading = false
                Toast.makeText(ctx, "Pesan suara tidak bisa diputar.", Toast.LENGTH_SHORT).show()
            }
        }
    }

    val fg = if (mine) Color.White else GM.Brand
    val restBar = if (mine) Color.White.copy(alpha = 0.38f) else GM.Brand.copy(alpha = 0.28f)
    val btnBg = if (mine) Color.White.copy(alpha = 0.22f) else GM.TileBlue.first
    val progress = if (total > 0) (pos / total.toFloat()).coerceIn(0f, 1f) else 0f

    Column(Modifier.widthIn(min = 210.dp, max = 250.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                Modifier.size(42.dp).clip(CircleShape).background(btnBg).pressable { toggle() },
                contentAlignment = Alignment.Center,
            ) {
                if (loading) {
                    CircularProgressIndicator(Modifier.size(20.dp), color = fg, strokeWidth = 2.dp)
                } else {
                    Icon(if (playing) Icons.Filled.Pause else Icons.Filled.PlayArrow, if (playing) "Jeda" else "Putar", tint = fg, modifier = Modifier.size(26.dp))
                }
            }
            Spacer(Modifier.width(10.dp))
            Waveform(
                seed = msgId, progress = progress, played = fg, rest = restBar,
                modifier = Modifier.weight(1f).height(30.dp),
                onSeek = { f ->
                    val mp = box.mp
                    if (mp != null && ready) {
                        val t = (f * total).toInt()
                        try { mp.seekTo(t) } catch (e: Exception) { }
                        pos = t
                    }
                },
            )
        }
        Row(Modifier.fillMaxWidth().padding(top = 3.dp), verticalAlignment = Alignment.CenterVertically) {
            Spacer(Modifier.width(52.dp))
            Text(
                fmtMs(if (playing || pos > 0) pos.toLong() else total.toLong()), color = fg.copy(alpha = 0.85f),
                fontSize = 11.sp, fontWeight = FontWeight.SemiBold,
            )
            if (ready) {
                Spacer(Modifier.width(8.dp))
                Box(
                    Modifier.clip(RoundedCornerShape(99.dp)).background(btnBg).pressable {
                        speed = when (speed) { 1f -> 1.5f; 1.5f -> 2f; else -> 1f }
                        val mp = box.mp
                        if (mp != null && playing) applySpeed(mp, speed)
                    }.padding(horizontal = 8.dp, vertical = 2.dp),
                ) {
                    Text(if (speed == 1f) "1x" else if (speed == 1.5f) "1,5x" else "2x", color = fg, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                }
            }
            Spacer(Modifier.weight(1f))
            meta()
        }
    }
}

/* ---------- Gelembung chat ---------- */

/** Jam + centang (terkirim / dibaca). */
@Composable
private fun Meta(time: String, mine: Boolean, read: Boolean, onMedia: Boolean = false, modifier: Modifier = Modifier) {
    val c = if (onMedia) Color.White else if (mine) Color.White.copy(alpha = 0.78f) else GM.Mute
    Row(
        if (onMedia) modifier.clip(RoundedCornerShape(99.dp)).background(Color(0x77000000)).padding(horizontal = 7.dp, vertical = 2.dp) else modifier,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(time, color = c, fontSize = 10.sp)
        if (mine) {
            Spacer(Modifier.width(3.dp))
            Icon(
                if (read) Icons.Filled.DoneAll else Icons.Filled.Done, if (read) "Dibaca" else "Terkirim",
                tint = if (read) Color(0xFF9FF2FF) else c, modifier = Modifier.size(13.dp),
            )
        }
    }
}

@Composable
fun ChatBubble(
    vm: AppViewModel, m: JSONObject, showAvatar: Boolean = true, tail: Boolean = true,
    readUpto: Long = 0L, animate: Boolean = false, onPreview: (String) -> Unit = {},
) {
    val who = m.optString("who")
    if (who == "sys") {
        Box(Modifier.fillMaxWidth().padding(vertical = 8.dp), contentAlignment = Alignment.Center) {
            Text(
                m.optString("body"), color = GM.Mute, fontSize = 11.sp, textAlign = TextAlign.Center, lineHeight = 15.sp,
                modifier = Modifier.widthIn(max = 300.dp).clip(RoundedCornerShape(14.dp)).background(GM.Soft)
                    .border(1.dp, GM.SoftLine, RoundedCornerShape(14.dp)).padding(horizontal = 12.dp, vertical = 6.dp),
            )
        }
        return
    }
    val mine = who == "me"
    val kind = m.optString("kind")
    val id = m.optLong("id")
    val read = mine && id <= readUpto
    val time = m.optString("t")
    val big = 20.dp
    val small = if (tail) 6.dp else big
    val shape = if (mine) RoundedCornerShape(big, big, small, big) else RoundedCornerShape(big, big, big, small)

    val a = remember { Animatable(if (animate) 0f else 1f) }
    LaunchedEffect(Unit) { if (animate) a.animateTo(1f, spring(dampingRatio = 0.7f, stiffness = 300f)) }

    Row(
        Modifier.fillMaxWidth().padding(top = if (tail) 1.dp else 0.dp, bottom = if (tail) 5.dp else 2.dp)
            .graphicsLayer {
                alpha = a.value.coerceIn(0f, 1f)
                val sc = 0.86f + 0.14f * a.value
                scaleX = sc; scaleY = sc
                translationY = (1f - a.value) * 28f
                transformOrigin = TransformOrigin(if (mine) 1f else 0f, 1f)
            },
        horizontalArrangement = if (mine) Arrangement.End else Arrangement.Start, verticalAlignment = Alignment.Bottom,
    ) {
        if (!mine) {
            if (showAvatar) Avatar(m.optString("name").ifBlank { m.optString("ini") }, siteUrl(m.optString("av")), 30.dp) else Spacer(Modifier.size(30.dp))
            Spacer(Modifier.width(8.dp))
        }
        val bg = if (mine) Modifier.background(GM.Grad) else Modifier.background(GM.Card).border(1.dp, GM.Line, shape)
        Box(Modifier.widthIn(max = 290.dp).clip(shape).then(bg).padding(if (kind == "image") 3.dp else 12.dp)) {
            when (kind) {
                "image" -> {
                    val u = siteUrl(m.optString("url"))
                    if (u != null) {
                        Box {
                            AuthImage(
                                vm, u,
                                Modifier.widthIn(max = 240.dp).heightIn(max = 300.dp).clip(RoundedCornerShape(17.dp))
                                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { onPreview(u) },
                            )
                            Meta(time, mine, read, onMedia = true, modifier = Modifier.align(Alignment.BottomEnd).padding(6.dp))
                        }
                    }
                }
                "audio" -> AudioBubble(vm, id, m.optInt("dur"), mine) { Meta(time, mine, read) }
                else -> Column {
                    Text(
                        m.optString("body"), color = if (mine) Color.White else GM.Ink, fontSize = 15.sp, lineHeight = 21.sp,
                    )
                    Meta(time, mine, read, modifier = Modifier.align(Alignment.End).padding(top = 3.dp))
                }
            }
        }
    }
}

@Composable
private fun DayChip(label: String) {
    Box(Modifier.fillMaxWidth().padding(vertical = 10.dp), contentAlignment = Alignment.Center) {
        Text(
            label, color = GM.Mute, fontSize = 11.sp, fontWeight = FontWeight.SemiBold,
            modifier = Modifier.clip(RoundedCornerShape(99.dp)).background(GM.Card).border(1.dp, GM.Line, RoundedCornerShape(99.dp))
                .padding(horizontal = 12.dp, vertical = 4.dp),
        )
    }
}

@Composable
private fun TypingBubble() {
    val t = rememberInfiniteTransition(label = "typing")
    Row(Modifier.fillMaxWidth().padding(top = 2.dp, bottom = 6.dp), verticalAlignment = Alignment.Bottom) {
        Spacer(Modifier.width(38.dp))
        Row(
            Modifier.clip(RoundedCornerShape(20.dp, 20.dp, 20.dp, 6.dp)).background(GM.Card)
                .border(1.dp, GM.Line, RoundedCornerShape(20.dp, 20.dp, 20.dp, 6.dp)).padding(horizontal = 14.dp, vertical = 13.dp),
            horizontalArrangement = Arrangement.spacedBy(5.dp), verticalAlignment = Alignment.CenterVertically,
        ) {
            for (i in 0 until 3) {
                val y by t.animateFloat(
                    0f, -5f, infiniteRepeatable(tween(380, easing = LinearEasing), RepeatMode.Reverse, StartOffset(i * 130)), label = "dot$i",
                )
                Box(Modifier.size(7.dp).graphicsLayer { translationY = y.dp.toPx() }.clip(CircleShape).background(GM.Mute))
            }
        }
    }
}

@Composable
private fun EmptyChat(title: String, text: String) {
    Column(
        Modifier.fillMaxSize().padding(28.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center,
    ) {
        Box(
            Modifier.rise(0).size(88.dp).clip(CircleShape).background(GM.Grad),
            contentAlignment = Alignment.Center,
        ) { Icon(Icons.Filled.SupportAgent, null, tint = Color.White, modifier = Modifier.size(44.dp)) }
        Spacer(Modifier.height(18.dp))
        Text(title, fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink, textAlign = TextAlign.Center, modifier = Modifier.rise(1))
        Spacer(Modifier.height(6.dp))
        Text(text, color = GM.Mute, fontSize = 13.sp, textAlign = TextAlign.Center, lineHeight = 19.sp, modifier = Modifier.rise(2))
        Spacer(Modifier.height(14.dp))
        Row(
            Modifier.rise(3).clip(RoundedCornerShape(99.dp)).background(GM.TileBlue.first).padding(horizontal = 14.dp, vertical = 7.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(Icons.Filled.Mic, null, tint = GM.TileBlue.second, modifier = Modifier.size(15.dp))
            Spacer(Modifier.width(6.dp))
            Text("Bisa kirim teks, foto, dan pesan suara", color = GM.TileBlue.second, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
        }
    }
}

/** Layar tampilan foto chat penuh. */
@Composable
private fun ImagePreview(vm: AppViewModel, url: String, onClose: () -> Unit) {
    Dialog(onDismissRequest = onClose, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Box(
            Modifier.fillMaxSize().background(Color(0xF2000000))
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { onClose() },
            contentAlignment = Alignment.Center,
        ) {
            AuthImage(vm, url, Modifier.fillMaxSize().padding(8.dp))
            IconButton(onClick = onClose, modifier = Modifier.align(Alignment.TopEnd).statusBarsPadding().padding(4.dp)) {
                Icon(Icons.Filled.Close, "Tutup", tint = Color.White)
            }
        }
    }
}

/* ---------- Kotak ketik + rekam suara ---------- */

@Composable
private fun RoundIconBtn(icon: androidx.compose.ui.graphics.vector.ImageVector, desc: String, enabled: Boolean, onClick: () -> Unit) {
    Box(
        Modifier.size(46.dp).clip(CircleShape).background(if (enabled) GM.TileBlue.first else GM.Line)
            .pressable { if (enabled) onClick() },
        contentAlignment = Alignment.Center,
    ) { Icon(icon, desc, tint = if (enabled) GM.TileBlue.second else GM.Mute) }
}

@Composable
private fun RecordingBar(elapsedMs: Long, levels: List<Float>, onCancel: () -> Unit, onSend: () -> Unit) {
    val pulse = rememberInfiniteTransition(label = "recdot")
    val dotA by pulse.animateFloat(0.25f, 1f, infiniteRepeatable(tween(650, easing = LinearEasing), RepeatMode.Reverse), label = "recdota")
    val bar = GM.Brand
    Row(
        Modifier.fillMaxWidth().padding(horizontal = 8.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            Modifier.size(46.dp).clip(CircleShape).background(GM.TileRose.first).pressable(onCancel),
            contentAlignment = Alignment.Center,
        ) { Icon(Icons.Filled.Delete, "Batalkan rekaman", tint = GM.Rose) }
        Spacer(Modifier.width(8.dp))
        Row(
            Modifier.weight(1f).heightIn(min = 46.dp).clip(RoundedCornerShape(24.dp)).background(chatFieldBg)
                .border(1.dp, GM.Line, RoundedCornerShape(24.dp)).padding(horizontal = 14.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(Modifier.size(10.dp).graphicsLayer { alpha = dotA }.clip(CircleShape).background(GM.Rose))
            Spacer(Modifier.width(8.dp))
            Text(fmtMs(elapsedMs), color = GM.Ink, fontWeight = FontWeight.Bold, fontSize = 14.sp)
            Spacer(Modifier.width(12.dp))
            Canvas(Modifier.weight(1f).height(28.dp)) {
                val n = 34
                val gap = 3.dp.toPx()
                val w = (size.width - gap * (n - 1)) / n
                val data = levels.toList().takeLast(n)
                for (k in 0 until n) {
                    val idx = k - (n - data.size)
                    val lv = if (idx >= 0) data[idx] else 0f
                    val h = (size.height * (0.12f + 0.88f * Math.sqrt(lv.toDouble()).toFloat())).coerceAtMost(size.height)
                    drawRoundRect(
                        color = if (idx >= 0) bar else bar.copy(alpha = 0.25f),
                        topLeft = Offset(k * (w + gap), (size.height - h) / 2f), size = Size(w, h), cornerRadius = CornerRadius(w / 2f, w / 2f),
                    )
                }
            }
        }
        Spacer(Modifier.width(8.dp))
        Box(
            Modifier.size(46.dp).clip(CircleShape).background(GM.Grad).pressable(onSend),
            contentAlignment = Alignment.Center,
        ) { Icon(Icons.Filled.Send, "Kirim pesan suara", tint = Color.White) }
    }
}

@Composable
private fun ChatInput(
    enabled: Boolean, hint: String,
    onSend: (String) -> Unit, onImage: (Uri) -> Unit, onVoice: (ByteArray, Int) -> Unit, onTyping: () -> Unit,
) {
    val ctx = LocalContext.current
    var text by remember { mutableStateOf("") }
    val recorder = remember { VoiceRecorder(ctx) }
    var recording by remember { mutableStateOf(false) }
    var elapsed by remember { mutableStateOf(0L) }
    val levels = remember { mutableStateListOf<Float>() }
    DisposableEffect(Unit) { onDispose { recorder.cancel() } }

    val pick = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri -> if (uri != null) onImage(uri) }

    val stopAndSend: () -> Unit = {
        val r = recorder.finish()
        recording = false
        if (r != null) onVoice(r.first, r.second) else Toast.makeText(ctx, "Rekaman terlalu pendek.", Toast.LENGTH_SHORT).show()
    }
    val cancelRec: () -> Unit = {
        recorder.cancel()
        recording = false
    }
    val beginRec: () -> Unit = {
        if (recorder.start()) {
            levels.clear()
            elapsed = 0L
            recording = true
        } else {
            Toast.makeText(ctx, "Mikrofon tidak bisa dipakai saat ini.", Toast.LENGTH_SHORT).show()
        }
    }
    val permLauncher = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (granted) beginRec() else Toast.makeText(ctx, "Izin mikrofon dibutuhkan untuk mengirim pesan suara.", Toast.LENGTH_LONG).show()
    }
    val onMic: () -> Unit = {
        if (ContextCompat.checkSelfPermission(ctx, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) beginRec()
        else permLauncher.launch(Manifest.permission.RECORD_AUDIO)
    }

    LaunchedEffect(recording) {
        while (recording) {
            delay(90)
            elapsed = recorder.elapsedMs()
            levels.add(recorder.level())
            if (levels.size > 80) levels.removeAt(0)
            if (elapsed >= VoiceRecorder.MAX_SEC * 1000L) {
                stopAndSend()
                break
            }
        }
    }
    LaunchedEffect(enabled) { if (!enabled && recording) cancelRec() }

    Column(Modifier.fillMaxWidth().background(GM.Card).navigationBarsPadding().imePadding()) {
        Box(Modifier.fillMaxWidth().height(1.dp).background(GM.Line))
        Crossfade(targetState = recording, label = "rec") { rec ->
            if (rec) {
                RecordingBar(elapsed, levels, cancelRec, stopAndSend)
            } else {
                Row(Modifier.fillMaxWidth().padding(horizontal = 8.dp, vertical = 8.dp), verticalAlignment = Alignment.Bottom) {
                    RoundIconBtn(Icons.Filled.Image, "Kirim foto", enabled) { pick.launch("image/*") }
                    Spacer(Modifier.width(8.dp))
                    Box(
                        Modifier.weight(1f).heightIn(min = 46.dp).clip(RoundedCornerShape(24.dp)).background(chatFieldBg)
                            .border(1.dp, GM.Line, RoundedCornerShape(24.dp)).padding(horizontal = 16.dp, vertical = 10.dp),
                        contentAlignment = Alignment.CenterStart,
                    ) {
                        BasicTextField(
                            value = text,
                            onValueChange = { text = it.take(1000); if (it.isNotBlank()) onTyping() },
                            enabled = enabled, maxLines = 5, cursorBrush = SolidColor(GM.Brand),
                            textStyle = TextStyle(color = GM.Ink, fontSize = 15.sp, lineHeight = 21.sp),
                            keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                            modifier = Modifier.fillMaxWidth(),
                            decorationBox = { inner ->
                                Box(contentAlignment = Alignment.CenterStart) {
                                    if (text.isEmpty()) Text(hint, color = GM.Mute, fontSize = 15.sp)
                                    inner()
                                }
                            },
                        )
                    }
                    Spacer(Modifier.width(8.dp))
                    val canSend = enabled && text.isNotBlank()
                    Crossfade(targetState = canSend, label = "sendmic") { send ->
                        if (send) {
                            Box(
                                Modifier.size(46.dp).clip(CircleShape).background(GM.Grad).pressable { onSend(text.trim()); text = "" },
                                contentAlignment = Alignment.Center,
                            ) { Icon(Icons.Filled.Send, "Kirim", tint = Color.White) }
                        } else {
                            Box(
                                Modifier.size(46.dp).clip(CircleShape)
                                    .background(if (enabled) GM.Grad else Brush.linearGradient(listOf(GM.Line, GM.Line)))
                                    .pressable { if (enabled) onMic() },
                                contentAlignment = Alignment.Center,
                            ) { Icon(Icons.Filled.Mic, "Rekam pesan suara", tint = if (enabled) Color.White else GM.Mute) }
                        }
                    }
                }
            }
        }
    }
}

/* ---------- Kerangka layar chat ---------- */

@Composable
private fun ChatFrame(
    title: String, sub: String, subTyping: Boolean, online: Boolean, avatarName: String, avatarUrl: String?,
    onBack: () -> Unit, menu: (@Composable () -> Unit)?,
    notice: String?, emptyTitle: String, emptyText: String, st: ChatState, vm: AppViewModel,
    inputEnabled: Boolean, hint: String, typing: Boolean, readUpto: Long,
    onSend: (String) -> Unit, onImage: (Uri) -> Unit, onVoice: (ByteArray, Int) -> Unit, onTyping: () -> Unit,
    maintContent: (@Composable () -> Unit)? = null,
) {
    val listState = rememberLazyListState()
    // Pesan yang sudah ada saat layar dibuka tidak dianimasikan; hanya pesan baru yang masuk setelahnya.
    var baseline by remember { mutableStateOf(-1L) }
    val seen = remember { HashSet<Long>() }
    var preview by remember { mutableStateOf<String?>(null) }
    LaunchedEffect(st.raw != null) {
        if (st.raw != null && baseline < 0) baseline = st.msgs.maxOfOrNull { it.optLong("id") } ?: 0L
    }

    val total = st.msgs.size
    val nearBottom by remember {
        derivedStateOf {
            val li = listState.layoutInfo
            val last = li.visibleItemsInfo.lastOrNull()?.index ?: -1
            last >= li.totalItemsCount - 2
        }
    }
    var firstScroll by remember { mutableStateOf(true) }
    LaunchedEffect(total, typing) {
        if (total == 0) return@LaunchedEffect
        val lastIdx = total - 1 + if (typing) 1 else 0
        val mineLast = st.msgs.last().optString("who") == "me"
        if (firstScroll) {
            listState.scrollToItem(lastIdx)
            firstScroll = false
        } else if (nearBottom || mineLast) {
            listState.animateScrollToItem(lastIdx)
        }
    }
    val scope = rememberCoroutineScope()

    Column(Modifier.fillMaxSize().background(GM.Bg)) {
        Row(
            Modifier.fillMaxWidth().background(GM.Card).statusBarsPadding().padding(horizontal = 8.dp, vertical = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, "Kembali") }
            Box(Modifier.size(44.dp)) {
                Avatar(avatarName, avatarUrl, 44.dp)
                if (online) {
                    Box(
                        Modifier.align(Alignment.BottomEnd).size(14.dp).clip(CircleShape).background(GM.Card).padding(2.dp)
                            .clip(CircleShape).background(GM.Green),
                    )
                }
            }
            Spacer(Modifier.width(10.dp))
            Column(Modifier.weight(1f)) {
                Text(title, fontWeight = FontWeight.ExtraBold, color = GM.Ink, fontSize = 16.sp, maxLines = 1)
                Text(sub, color = if (subTyping) GM.Brand else GM.Mute, fontSize = 12.sp, maxLines = 1, fontWeight = if (subTyping) FontWeight.SemiBold else FontWeight.Normal)
            }
            menu?.invoke()
        }
        Box(
            Modifier.fillMaxWidth().height(2.dp)
                .background(Brush.horizontalGradient(listOf(GM.Brand.copy(alpha = 0.0f), GM.Brand.copy(alpha = 0.55f), Lux.Gold.copy(alpha = 0.75f), GM.TileViolet.second.copy(alpha = 0.55f), GM.TileViolet.second.copy(alpha = 0.0f)))),
        )
        if (maintContent != null) {
            // Maintenance: seperti website, isi chat dan kotak ketik disembunyikan, diganti panel + hitung mundur.
            Column(
                Modifier.weight(1f).fillMaxWidth().verticalScroll(rememberScrollState()).padding(14.dp),
                verticalArrangement = Arrangement.Center,
            ) { maintContent() }
        } else {
            if (notice != null) Box(Modifier.padding(horizontal = 12.dp, vertical = 8.dp)) { Notice(notice, GM.TileAmber) }
            if (vm.chatUploading) {
                LinearProgressIndicator(Modifier.fillMaxWidth().height(3.dp), color = GM.Brand, trackColor = Color.Transparent)
            }
            Box(Modifier.weight(1f).fillMaxWidth()) {
                if (st.msgs.isEmpty() && st.error == null) EmptyChat(emptyTitle, emptyText)
                LazyColumn(
                    Modifier.fillMaxSize(), state = listState,
                    contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 12.dp, vertical = 10.dp),
                ) {
                    itemsIndexed(st.msgs, key = { _, m -> m.optLong("id") }) { i, m ->
                        val prev = st.msgs.getOrNull(i - 1)
                        val next = st.msgs.getOrNull(i + 1)
                        val d = m.optString("d")
                        val id = m.optLong("id")
                        val animate = remember(id) { baseline >= 0 && id > baseline && seen.add(id) }
                        Column(Modifier.fillMaxWidth()) {
                            if (d.isNotBlank() && (prev == null || prev.optString("d") != d)) DayChip(dayLabel(d))
                            val grouped = next != null && sameSender(m, next)
                            ChatBubble(
                                vm, m, showAvatar = !grouped, tail = !grouped, readUpto = readUpto, animate = animate,
                                onPreview = { preview = it },
                            )
                        }
                    }
                    if (typing) item(key = "typing") { TypingBubble() }
                }
                Column(Modifier.align(Alignment.BottomEnd).padding(14.dp)) {
                    AnimatedVisibility(
                        visible = !nearBottom && total > 0,
                        enter = fadeIn() + scaleIn(), exit = fadeOut() + scaleOut(),
                    ) {
                        Box(
                            Modifier.size(42.dp).clip(CircleShape).background(GM.Card).border(1.dp, GM.Line, CircleShape)
                                .pressable { scope.launch { listState.animateScrollToItem((total - 1).coerceAtLeast(0) + if (typing) 1 else 0) } },
                            contentAlignment = Alignment.Center,
                        ) { Icon(Icons.Filled.KeyboardArrowDown, "Ke pesan terbaru", tint = GM.Brand) }
                    }
                }
            }
            ChatInput(inputEnabled, hint, onSend, onImage, onVoice, onTyping)
        }
    }
    preview?.let { ImagePreview(vm, it) { preview = null } }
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
    val typing = status == "active" && info?.optBoolean("typing") == true
    ChatFrame(
        title = if (status == "active") (info?.optString("staff_name") ?: "Live Chat") else "Live Chat Support", sub = sub,
        subTyping = typing, online = status == "active" || (raw?.optInt("online") ?: 0) > 0,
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
        notice = st.error ?: if (maint) "Live chat sedang maintenance. Coba lagi nanti." else if (status == "waiting") "Kamu dalam antrean. Boleh kirim pesan, foto, atau pesan suara sambil menunggu; tim kami akan membalas segera." else null,
        emptyTitle = "Halo! Ada yang bisa kami bantu?",
        emptyText = greeting.ifBlank { "Tulis pesan atau kirim pesan suara untuk memulai chat dengan tim kami." },
        st = st, vm = vm, inputEnabled = st.error == null && !maint, hint = "Tulis pesan…",
        typing = typing, readUpto = info?.optLong("read_upto") ?: 0L,
        onSend = { vm.chatSend(false, it) }, onImage = { vm.chatImage(false, it) },
        onVoice = { b, d -> vm.chatVoice(false, b, d) }, onTyping = { vm.chatTyping(false) },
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
    val typing = info?.optBoolean("typing") == true
    ChatFrame(
        title = info?.optString("name") ?: "Chat", sub = sub, subTyping = typing, online = status == "active",
        avatarName = info?.optString("name") ?: "?", avatarUrl = siteUrl(info?.optString("av")),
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
        emptyTitle = "Belum ada pesan", emptyText = "Percakapan ini masih kosong. Ambil chat lalu balas dengan teks, foto, atau pesan suara.",
        st = st, vm = vm, inputEnabled = st.error == null && mine, hint = if (mine) "Balas pesan…" else "Ambil chat dulu untuk membalas",
        typing = typing, readUpto = info?.optLong("read_upto") ?: 0L,
        onSend = { vm.chatSend(true, it) }, onImage = { vm.chatImage(true, it) },
        onVoice = { b, d -> vm.chatVoice(true, b, d) }, onTyping = { vm.chatTyping(true) },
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
