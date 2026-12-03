package com.glitchmods.glitchmail

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.heightIn
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.KeyboardArrowDown
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.animation.core.keyframes
import androidx.compose.foundation.interaction.collectIsFocusedAsState
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.Role
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.ErrorOutline
import androidx.compose.material.icons.filled.Info
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import coil.compose.AsyncImage
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.lerp
import kotlinx.coroutines.delay
import org.json.JSONArray
import org.json.JSONObject
import java.text.NumberFormat
import java.util.Locale

/* ---------- Helper data ---------- */

fun JSONObject.str(name: String): String? = if (isNull(name)) null else optString(name)

fun JSONArray?.objs(): List<JSONObject> {
    if (this == null) return emptyList()
    val out = ArrayList<JSONObject>()
    for (i in 0 until length()) out.add(getJSONObject(i))
    return out
}

fun JSONArray?.strs(): List<String> {
    if (this == null) return emptyList()
    val out = ArrayList<String>()
    for (i in 0 until length()) out.add(getString(i))
    return out
}

fun rp(n: Long): String = "Rp " + NumberFormat.getInstance(Locale.forLanguageTag("id-ID")).format(n)

fun statusInfo(s: String): Pair<String, Pair<Color, Color>> = when (s) {
    "pending" -> "Menunggu ACC" to GM.TileAmber
    "approved" -> "Disetujui" to GM.TileGreen
    "rejected" -> "Ditolak" to GM.TileRose
    "processing" -> "Diproses" to GM.TileSky
    "paid" -> "Dibayar" to GM.TileGreen
    else -> s to GM.TileSlate
}

/* ---------- Animasi ---------- */

/** Muncul dari bawah dengan pegas (memantul halus), berurutan seperti efek "rise" di website. */
fun Modifier.rise(index: Int = 0): Modifier = composed {
    val a = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay((index * 70L).coerceAtMost(560L))
        a.animateTo(1f, spring(dampingRatio = 0.72f, stiffness = 170f))
    }
    this.graphicsLayer {
        alpha = a.value.coerceIn(0f, 1f)
        translationY = (1f - a.value) * 56f
        val sc = 0.94f + 0.06f * a.value
        scaleX = sc; scaleY = sc
    }
}

/** Efek ditekan: mengecil + sedikit redup lalu memantul kembali, disertai getar halus. */
fun Modifier.pressable(onClick: () -> Unit): Modifier = composed {
    val src = remember { MutableInteractionSource() }
    val pressed by src.collectIsPressedAsState()
    val haptic = LocalHapticFeedback.current
    val sc by animateFloatAsState(if (pressed) 0.93f else 1f, spring(dampingRatio = 0.5f, stiffness = 520f), label = "press")
    val al by animateFloatAsState(if (pressed) 0.82f else 1f, tween(120), label = "pressa")
    this
        .graphicsLayer { scaleX = sc; scaleY = sc; alpha = al }
        .clickable(interactionSource = src, indication = null) {
            haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
            onClick()
        }
}

fun Modifier.shimmer(): Modifier = composed {
    val t = rememberInfiniteTransition(label = "shimmer")
    val x by t.animateFloat(0f, 1f, infiniteRepeatable(tween(1200, easing = LinearEasing)), label = "shx")
    val base = if (GM.dark) Color(0xFF1B2744) else Color(0xFFE9EDF7)
    val hi = if (GM.dark) Color(0xFF2B3C66) else Color(0xFFF7F9FD)
    this.background(
        Brush.horizontalGradient(
            listOf(base, hi, base),
            startX = x * 700f - 350f, endX = x * 700f + 350f
        )
    )
}

/** Angka naik dari 0 ke nilai akhir. */
@Composable
fun countUp(target: Long): Long {
    val a = remember { Animatable(0f) }
    LaunchedEffect(target) { a.animateTo(target.toFloat(), tween(1000, easing = FastOutSlowInEasing)) }
    return a.value.toLong()
}

@Composable
fun AnimBar(progress: Float, modifier: Modifier = Modifier, brush: Brush = GM.Grad) {
    val a = remember { Animatable(0f) }
    LaunchedEffect(progress) { a.animateTo(progress.coerceIn(0f, 1f), tween(900, easing = FastOutSlowInEasing)) }
    Box(modifier.fillMaxWidth().height(10.dp).clip(CircleShape).background(GM.Line)) {
        Box(Modifier.fillMaxHeight().fillMaxWidth(a.value).clip(CircleShape).background(brush))
    }
}

@Composable
fun SkeletonBlock(height: Dp = 90.dp) {
    Box(Modifier.fillMaxWidth().height(height).clip(RoundedCornerShape(24.dp)).shimmer())
}

@Composable
fun SkeletonList(count: Int = 3, height: Dp = 84.dp) {
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) { repeat(count) { SkeletonBlock(height) } }
}

/* ---------- Komponen dasar ---------- */

@Composable
fun GCard(modifier: Modifier = Modifier, content: @Composable ColumnScope.() -> Unit) {
    Card(
        modifier = modifier.fillMaxWidth().luxCard(),
        shape = RoundedCornerShape(24.dp),
        colors = CardDefaults.cardColors(containerColor = GM.Card),
        border = BorderStroke(
            1.dp,
            Brush.linearGradient(listOf(GM.Brand.copy(alpha = 0.30f), GM.Line, Lux.Gold.copy(alpha = 0.42f))),
        ),
    ) { Column(Modifier.padding(16.dp), content = content) }
}

@Composable
fun Tile(icon: ImageVector, c: Pair<Color, Color>, size: Dp = 46.dp) = LuxTile(icon, c, size)

/** Tombol utama: gradasi, kilau yang melintas, memantul saat ditekan, getar halus, dan spinner saat "Memproses...". */
@Composable
fun GButton(text: String, enabled: Boolean = true, color: Color = GM.Brand, onClick: () -> Unit) {
    val src = remember { MutableInteractionSource() }
    val pressed by src.collectIsPressedAsState()
    val haptic = LocalHapticFeedback.current
    val sc by animateFloatAsState(if (pressed && enabled) 0.95f else 1f, spring(dampingRatio = 0.5f, stiffness = 520f), label = "gbtn")
    val inf = rememberInfiniteTransition(label = "gshine")
    val sweep by inf.animateFloat(
        -0.4f, 1.5f,
        infiniteRepeatable(keyframes { durationMillis = 3800; -0.4f at 0; 1.5f at 1300; 1.5f at 3800 }),
        label = "gsweep",
    )
    val bg: Brush = when {
        !enabled -> SolidColor(GM.Mute.copy(alpha = 0.4f))
        color == GM.Brand -> GM.Grad
        else -> SolidColor(color)
    }
    val busy = text.endsWith("...") || text.endsWith("\u2026")
    Box(
        Modifier.fillMaxWidth().height(52.dp)
            .graphicsLayer { scaleX = sc; scaleY = sc }
            .clip(RoundedCornerShape(16.dp)).background(bg)
            .clickable(interactionSource = src, indication = null, enabled = enabled, role = Role.Button) {
                haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
                onClick()
            }
            .drawWithContent {
                drawContent()
                if (enabled && sweep > -0.3f && sweep < 1.4f) {
                    val x = sweep * size.width
                    drawRect(
                        Brush.linearGradient(
                            listOf(Color.White.copy(alpha = 0f), Color.White.copy(alpha = 0.38f), Color.White.copy(alpha = 0f)),
                            start = Offset(x - 90f, 0f), end = Offset(x + 90f, size.height * 0.6f),
                        )
                    )
                }
                if (pressed && enabled) drawRect(Color.White.copy(alpha = 0.12f))
            },
        contentAlignment = Alignment.Center,
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            if (busy) {
                CircularProgressIndicator(Modifier.size(18.dp), color = Color.White, strokeWidth = 2.dp)
                Spacer(Modifier.width(10.dp))
            }
            Text(text, color = Color.White, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
fun GField(
    value: String, onChange: (String) -> Unit, label: String, modifier: Modifier = Modifier,
    icon: ImageVector? = null, keyboard: KeyboardType = KeyboardType.Text, multiline: Boolean = false,
    trailing: @Composable (() -> Unit)? = null, visual: VisualTransformation = VisualTransformation.None,
) {
    val src = remember { MutableInteractionSource() }
    val focused by src.collectIsFocusedAsState()
    val sc by animateFloatAsState(if (focused) 1.012f else 1f, spring(dampingRatio = 0.6f, stiffness = 350f), label = "gfield")
    val bw by animateColorAsState(if (focused) GM.Brand else GM.Line, tween(200), label = "gfieldb")
    OutlinedTextField(
        value = value, onValueChange = onChange, modifier = modifier.fillMaxWidth().graphicsLayer { scaleX = sc; scaleY = sc },
        label = { Text(label) },
        leadingIcon = if (icon != null) { { Icon(icon, null) } } else null,
        trailingIcon = trailing,
        singleLine = !multiline, minLines = if (multiline) 5 else 1,
        keyboardOptions = KeyboardOptions(keyboardType = keyboard),
        visualTransformation = visual,
        interactionSource = src,
        shape = RoundedCornerShape(16.dp),
        colors = OutlinedTextFieldDefaults.colors(focusedBorderColor = GM.Brand, unfocusedBorderColor = bw, focusedLabelColor = GM.Brand),
    )
}

/** Pilihan dropdown (mis. bank / e-wallet): kotak berlabel, panah berputar, daftar menurun selebar kotak, centang di pilihan aktif. */
@Composable
fun GDropdown(
    value: String, options: List<String>, label: String,
    modifier: Modifier = Modifier,
    onSelect: (String) -> Unit,
) {
    var open by remember { mutableStateOf(false) }
    var widthPx by remember { mutableStateOf(0) }
    val rot by animateFloatAsState(if (open) 180f else 0f, spring(dampingRatio = 0.6f, stiffness = 350f), label = "ddrot")
    val border by animateColorAsState(if (open) GM.Brand else GM.Line, tween(200), label = "ddborder")
    val shape = RoundedCornerShape(16.dp)
    Box(modifier.fillMaxWidth().onGloballyPositioned { widthPx = it.size.width }) {
        Row(
            Modifier.fillMaxWidth().height(60.dp)
                .pressable { if (options.isNotEmpty()) open = true }
                .clip(shape).border(if (open) 2.dp else 1.dp, border, shape)
                .padding(horizontal = 16.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Column(Modifier.weight(1f)) {
                Text(label, color = if (open) GM.Brand else GM.Mute, fontSize = 11.sp, fontWeight = FontWeight.SemiBold)
                Text(
                    value.ifBlank { "Pilih..." }, color = if (value.isBlank()) GM.Mute else GM.Ink,
                    fontSize = 16.sp, fontWeight = FontWeight.Bold, maxLines = 1,
                )
            }
            Icon(
                Icons.Filled.KeyboardArrowDown, "Buka pilihan", tint = if (open) GM.Brand else GM.Mute,
                modifier = Modifier.size(26.dp).graphicsLayer { rotationZ = rot },
            )
        }
        DropdownMenu(
            expanded = open, onDismissRequest = { open = false },
            modifier = Modifier.width(with(LocalDensity.current) { widthPx.toDp() }).heightIn(max = 320.dp).background(GM.Card),
        ) {
            options.forEach { o ->
                DropdownMenuItem(
                    text = { Text(o, color = if (o == value) GM.Brand else GM.Ink, fontWeight = if (o == value) FontWeight.Bold else FontWeight.Medium) },
                    onClick = { onSelect(o); open = false },
                    trailingIcon = if (o == value) { { Icon(Icons.Filled.Check, null, tint = GM.Brand, modifier = Modifier.size(20.dp)) } } else null,
                )
            }
        }
    }
}

@Composable
fun ChoiceChip(text: String, selected: Boolean, onClick: () -> Unit) {
    val bg by animateColorAsState(if (selected) GM.Brand else GM.Card, label = "chipbg")
    val fg by animateColorAsState(if (selected) Color.White else GM.Ink2, label = "chipfg")
    Box(
        Modifier.clip(RoundedCornerShape(14.dp)).background(bg)
            .border(1.dp, if (selected) GM.Brand else GM.Line, RoundedCornerShape(14.dp))
            .pressable(onClick).padding(horizontal = 14.dp, vertical = 10.dp)
    ) { Text(text, color = fg, fontWeight = FontWeight.SemiBold, fontSize = 13.sp) }
}

@Composable
fun StatusPill(status: String) {
    val (label, c) = statusInfo(status)
    Box(Modifier.clip(RoundedCornerShape(99.dp)).background(c.first).padding(horizontal = 10.dp, vertical = 4.dp)) {
        Text(label, color = c.second, fontSize = 11.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun SectionTitle(text: String) = LuxSectionTitle(text)

@Composable
fun Hero(icon: ImageVector, title: String, sub: String, tile: Pair<Color, Color>) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Tile(icon, tile, 56.dp)
        Spacer(Modifier.width(14.dp))
        Column {
            Text(title, fontSize = 22.sp, fontWeight = FontWeight.ExtraBold, color = GM.Ink)
            if (sub.isNotBlank()) Text(sub, color = GM.Mute, fontSize = 13.sp)
        }
    }
}

@Composable
fun Notice(text: String, tile: Pair<Color, Color> = GM.TileBlue, icon: ImageVector = Icons.Filled.Info) {
    Row(
        Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)).background(tile.first).padding(14.dp),
        verticalAlignment = Alignment.Top,
    ) {
        Icon(icon, null, tint = tile.second, modifier = Modifier.size(20.dp))
        Spacer(Modifier.width(10.dp))
        Text(text, color = GM.Ink2, fontSize = 13.sp)
    }
}

@Composable
fun EmptyState(icon: ImageVector, text: String) {
    Column(Modifier.fillMaxWidth().padding(vertical = 28.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Tile(icon, GM.TileSlate, 56.dp)
        Spacer(Modifier.height(10.dp))
        Text(text, color = GM.Mute, textAlign = TextAlign.Center, fontSize = 13.sp)
    }
}

@Composable
fun Avatar(name: String, url: String?, size: Dp = 44.dp) {
    Box(Modifier.size(size).clip(RoundedCornerShape(size / 3)).background(GM.Grad), contentAlignment = Alignment.Center) {
        if (url != null) {
            AsyncImage(model = url, contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
        } else {
            Text(name.trim().firstOrNull()?.uppercase() ?: "G", color = Color.White, fontWeight = FontWeight.Bold, fontSize = (size.value * 0.4f).sp)
        }
    }
}

/** Halaman dalam (sub-menu) dengan tombol kembali. */
@Composable
fun SubScaffold(title: String, onBack: () -> Unit, content: @Composable ColumnScope.() -> Unit) {
    Column(Modifier.fillMaxSize().background(GM.Bg)) {
        Row(
            Modifier.fillMaxWidth().background(GM.Card).statusBarsPadding().padding(horizontal = 8.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            IconButton(onClick = onBack) { Icon(Icons.AutoMirrored.Filled.ArrowBack, "Kembali") }
            Text(title, fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink, modifier = Modifier.revealTitle())
        }
        Box(
            Modifier.fillMaxWidth().height(2.dp)
                .background(Brush.horizontalGradient(listOf(GM.Brand.copy(alpha = 0.0f), GM.Brand.copy(alpha = 0.55f), Lux.Gold.copy(alpha = 0.75f), GM.TileViolet.second.copy(alpha = 0.55f), GM.TileViolet.second.copy(alpha = 0.0f))))
        )
        Column(
            Modifier.weight(1f).navigationBarsPadding().verticalScroll(rememberScrollState()).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp), content = content,
        )
    }
}

@Composable
fun ResultDialog(info: DialogInfo, onDismiss: () -> Unit) {
    Dialog(onDismissRequest = onDismiss) {
        Card(
            modifier = Modifier.popIn(),
            shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = GM.Card),
        ) {
            Column(Modifier.padding(24.dp).fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
                val s = remember { Animatable(0f) }
                val shakeA = remember { Animatable(0f) }
                LaunchedEffect(Unit) {
                    s.animateTo(1f, spring(dampingRatio = 0.4f, stiffness = 260f))
                }
                LaunchedEffect(Unit) {
                    if (!info.ok) {
                        delay(250)
                        shakeA.animateTo(1f, tween(480, easing = LinearEasing))
                    }
                }
                val c = if (info.ok) GM.TileGreen else GM.TileRose
                Box(Modifier.size(124.dp), contentAlignment = Alignment.Center) {
                    if (info.ok) SuccessBurst(GM.Green, Modifier.fillMaxSize())
                    Box(
                        Modifier.size(76.dp)
                            .graphicsLayer {
                                scaleX = s.value; scaleY = s.value
                                translationX = kotlin.math.sin(shakeA.value * 6f * Math.PI.toFloat()) * (1f - shakeA.value) * 18f
                            }
                            .clip(CircleShape).background(c.first),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(if (info.ok) Icons.Filled.CheckCircle else Icons.Filled.ErrorOutline, null, tint = c.second, modifier = Modifier.size(42.dp))
                    }
                }
                Spacer(Modifier.height(8.dp))
                Text(info.title, fontWeight = FontWeight.ExtraBold, fontSize = 20.sp, color = GM.Ink, modifier = Modifier.rise(1))
                Spacer(Modifier.height(6.dp))
                Text(info.message, color = GM.Ink2, textAlign = TextAlign.Center, modifier = Modifier.rise(2))
                Spacer(Modifier.height(20.dp))
                GButton("OK", color = if (info.ok) GM.Green else GM.Brand, onClick = onDismiss)
            }
        }
    }
}
