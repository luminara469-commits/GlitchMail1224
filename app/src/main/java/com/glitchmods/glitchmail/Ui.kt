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

/** Muncul pelan dari bawah, berurutan (efek "rise" seperti website). */
fun Modifier.rise(index: Int = 0): Modifier = composed {
    val a = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay((index * 60L).coerceAtMost(480L))
        a.animateTo(1f, tween(450, easing = FastOutSlowInEasing))
    }
    this.graphicsLayer {
        alpha = a.value
        translationY = (1f - a.value) * 48f
    }
}

/** Efek ditekan: mengecil lalu memantul kembali. */
fun Modifier.pressable(onClick: () -> Unit): Modifier = composed {
    val src = remember { MutableInteractionSource() }
    val pressed by src.collectIsPressedAsState()
    val sc by animateFloatAsState(if (pressed) 0.95f else 1f, spring(dampingRatio = 0.55f, stiffness = 500f), label = "press")
    this
        .graphicsLayer { scaleX = sc; scaleY = sc }
        .clickable(interactionSource = src, indication = null, onClick = onClick)
}

fun Modifier.shimmer(): Modifier = composed {
    val t = rememberInfiniteTransition(label = "shimmer")
    val x by t.animateFloat(0f, 1f, infiniteRepeatable(tween(1200, easing = LinearEasing)), label = "shx")
    this.background(
        Brush.horizontalGradient(
            listOf(Color(0xFFE9EDF7), Color(0xFFF7F9FD), Color(0xFFE9EDF7)),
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
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(24.dp),
        colors = CardDefaults.cardColors(containerColor = GM.Card),
        border = BorderStroke(1.dp, GM.Line),
    ) { Column(Modifier.padding(16.dp), content = content) }
}

@Composable
fun Tile(icon: ImageVector, c: Pair<Color, Color>, size: Dp = 46.dp) {
    Box(Modifier.size(size).clip(RoundedCornerShape(size / 3)).background(c.first), contentAlignment = Alignment.Center) {
        Icon(icon, null, tint = c.second, modifier = Modifier.size(size * 0.5f))
    }
}

@Composable
fun GButton(text: String, enabled: Boolean = true, color: Color = GM.Brand, onClick: () -> Unit) {
    Button(
        onClick = onClick, enabled = enabled,
        modifier = Modifier.fillMaxWidth().height(52.dp),
        shape = RoundedCornerShape(16.dp),
        colors = ButtonDefaults.buttonColors(containerColor = color),
    ) { Text(text, fontWeight = FontWeight.Bold) }
}

@Composable
fun GField(
    value: String, onChange: (String) -> Unit, label: String, modifier: Modifier = Modifier,
    icon: ImageVector? = null, keyboard: KeyboardType = KeyboardType.Text, multiline: Boolean = false,
    trailing: @Composable (() -> Unit)? = null, visual: VisualTransformation = VisualTransformation.None,
) {
    OutlinedTextField(
        value = value, onValueChange = onChange, modifier = modifier.fillMaxWidth(),
        label = { Text(label) },
        leadingIcon = if (icon != null) { { Icon(icon, null) } } else null,
        trailingIcon = trailing,
        singleLine = !multiline, minLines = if (multiline) 5 else 1,
        keyboardOptions = KeyboardOptions(keyboardType = keyboard),
        visualTransformation = visual,
        shape = RoundedCornerShape(16.dp),
        colors = OutlinedTextFieldDefaults.colors(focusedBorderColor = GM.Brand, unfocusedBorderColor = GM.Line, focusedLabelColor = GM.Brand),
    )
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
fun SectionTitle(text: String) {
    Text(text, fontWeight = FontWeight.ExtraBold, fontSize = 16.sp, color = GM.Ink)
}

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
            Text(title, fontWeight = FontWeight.ExtraBold, fontSize = 18.sp, color = GM.Ink)
        }
        Column(
            Modifier.weight(1f).navigationBarsPadding().verticalScroll(rememberScrollState()).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp), content = content,
        )
    }
}

@Composable
fun ResultDialog(info: DialogInfo, onDismiss: () -> Unit) {
    Dialog(onDismissRequest = onDismiss) {
        Card(shape = RoundedCornerShape(28.dp), colors = CardDefaults.cardColors(containerColor = GM.Card)) {
            Column(Modifier.padding(24.dp).fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
                val s = remember { Animatable(0f) }
                LaunchedEffect(Unit) { s.animateTo(1f, spring(dampingRatio = 0.45f, stiffness = 300f)) }
                val c = if (info.ok) GM.TileGreen else GM.TileRose
                Box(
                    Modifier.size(76.dp).graphicsLayer { scaleX = s.value; scaleY = s.value }.clip(CircleShape).background(c.first),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(if (info.ok) Icons.Filled.CheckCircle else Icons.Filled.ErrorOutline, null, tint = c.second, modifier = Modifier.size(42.dp))
                }
                Spacer(Modifier.height(16.dp))
                Text(info.title, fontWeight = FontWeight.ExtraBold, fontSize = 20.sp, color = GM.Ink)
                Spacer(Modifier.height(6.dp))
                Text(info.message, color = GM.Ink2, textAlign = TextAlign.Center)
                Spacer(Modifier.height(20.dp))
                GButton("OK", color = if (info.ok) GM.Green else GM.Brand, onClick = onDismiss)
            }
        }
    }
}
