package com.glitchmods.glitchmail

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.PressInteraction
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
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
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

/* =====================================================================
 * Premium.kt (v3.5.0) — animasi "mahal" + komponen layar Referral
 * ===================================================================== */

/** Satu kilau cahaya diagonal yang melintas sekali (dipakai ikon menu, kartu bagikan). */
fun Modifier.shineOnce(delayMs: Long = 400L, durationMs: Int = 1000): Modifier = composed {
    val p = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay(delayMs)
        p.animateTo(1f, tween(durationMs, easing = FastOutSlowInEasing))
    }
    this.drawWithContent {
        drawContent()
        val v = p.value
        if (v > 0f && v < 1f) {
            val x = -size.width * 0.4f + v * size.width * 1.8f
            drawRect(
                Brush.linearGradient(
                    listOf(Color.Transparent, Color.White.copy(alpha = 0.38f), Color.Transparent),
                    start = Offset(x, 0f), end = Offset(x + size.width * 0.35f, size.height * 0.5f),
                )
            )
        }
    }
}

/** Judul halaman dalam: meluncur masuk dari kiri sambil memudar. */
fun Modifier.revealTitle(): Modifier = composed {
    val a = remember { Animatable(0f) }
    LaunchedEffect(Unit) { a.animateTo(1f, spring(dampingRatio = 0.8f, stiffness = 220f)) }
    this.graphicsLayer {
        alpha = a.value.coerceIn(0f, 1f)
        translationX = (1f - a.value) * -40f
    }
}

/** Muncul pelan dari bawah (lebih lembut dari rise), untuk isi di dalam satu kartu besar. */
fun Modifier.reveal(index: Int = 0): Modifier = composed {
    val a = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay(160L + (index * 90L).coerceAtMost(900L))
        a.animateTo(1f, spring(dampingRatio = 0.8f, stiffness = 190f))
    }
    this.graphicsLayer {
        alpha = a.value.coerceIn(0f, 1f)
        translationY = (1f - a.value) * 36f
    }
}

/** Ikon menu muncul berundak: membesar dari kecil, sedikit berputar, memantul. */
fun Modifier.cascade(index: Int): Modifier = composed {
    val a = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay((index * 45L).coerceAtMost(520L))
        a.animateTo(1f, spring(dampingRatio = 0.55f, stiffness = 260f))
    }
    this.graphicsLayer {
        val v = a.value
        alpha = v.coerceIn(0f, 1f)
        val s = 0.5f + 0.5f * v
        scaleX = s; scaleY = s
        translationY = (1f - v) * 40f
        rotationZ = (1f - v) * -8f
    }
}

/**
 * Tekan bergaya 3D: item miring ke arah titik sentuh, mengecil, lalu memantul kembali.
 * Tetap memakai clickable supaya TalkBack dan fokus keyboard berfungsi.
 */
fun Modifier.luxPress(onClick: () -> Unit): Modifier = composed {
    val haptic = LocalHapticFeedback.current
    val src = remember { MutableInteractionSource() }
    val scope = rememberCoroutineScope()
    var box by remember { mutableStateOf(IntSize.Zero) }
    val rx = remember { Animatable(0f) }
    val ry = remember { Animatable(0f) }
    val sc = remember { Animatable(1f) }
    LaunchedEffect(src) {
        src.interactions.collect { i ->
            when (i) {
                is PressInteraction.Press -> {
                    val w = box.width.coerceAtLeast(1)
                    val h = box.height.coerceAtLeast(1)
                    val nx = (i.pressPosition.x / w - 0.5f) * 2f
                    val ny = (i.pressPosition.y / h - 0.5f) * 2f
                    scope.launch { sc.animateTo(0.9f, spring(dampingRatio = 0.55f, stiffness = 600f)) }
                    scope.launch { ry.animateTo(nx * 16f, spring(dampingRatio = 0.6f, stiffness = 500f)) }
                    scope.launch { rx.animateTo(-ny * 16f, spring(dampingRatio = 0.6f, stiffness = 500f)) }
                }
                is PressInteraction.Release, is PressInteraction.Cancel -> {
                    scope.launch { sc.animateTo(1f, spring(dampingRatio = 0.4f, stiffness = 380f)) }
                    scope.launch { ry.animateTo(0f, spring(dampingRatio = 0.4f, stiffness = 380f)) }
                    scope.launch { rx.animateTo(0f, spring(dampingRatio = 0.4f, stiffness = 380f)) }
                }
                else -> {}
            }
        }
    }
    this
        .onSizeChanged { box = it }
        .graphicsLayer {
            rotationX = rx.value
            rotationY = ry.value
            scaleX = sc.value
            scaleY = sc.value
            cameraDistance = 14f * density
        }
        .clickable(interactionSource = src, indication = null) {
            haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
            onClick()
        }
}

/** Dua cahaya lembut yang berputar pelan di belakang kartu (efek aurora). */
fun Modifier.auroraSheen(
    a: Color = Color.White.copy(alpha = 0.22f),
    b: Color = Color(0xFFB794F6).copy(alpha = 0.30f),
): Modifier = composed {
    val t = rememberInfiniteTransition(label = "sheen")
    val p by t.animateFloat(0f, 1f, infiniteRepeatable(tween(9000, easing = LinearEasing)), label = "sheenp")
    this.drawBehind {
        val ang = (p * 2f * PI.toFloat())
        val c1 = Offset(size.width * (0.5f + 0.45f * cos(ang)), size.height * (0.5f + 0.5f * sin(ang)))
        val c2 = Offset(size.width * (0.5f - 0.45f * cos(ang)), size.height * (0.5f - 0.5f * sin(ang)))
        val r = size.maxDimension * 0.6f
        drawCircle(Brush.radialGradient(listOf(a, Color.Transparent), center = c1, radius = r), radius = r, center = c1)
        drawCircle(Brush.radialGradient(listOf(b, Color.Transparent), center = c2, radius = r), radius = r, center = c2)
    }
}

/** Bintang kecil yang berkelip di sekeliling ikon. */
@Composable
private fun Sparkles(modifier: Modifier, color: Color) {
    val t = rememberInfiniteTransition(label = "spk")
    val p by t.animateFloat(0f, 1f, infiniteRepeatable(tween(2600, easing = LinearEasing)), label = "spkp")
    Canvas(modifier) {
        val pts = listOf(Offset(.12f, .25f), Offset(.88f, .2f), Offset(.2f, .8f), Offset(.85f, .78f), Offset(.5f, .05f), Offset(.5f, .95f))
        pts.forEachIndexed { i, o ->
            val ph = (p + i / 6f) % 1f
            val a = sin(ph * PI.toFloat()).coerceIn(0f, 1f)
            val c = Offset(size.width * o.x, size.height * o.y)
            val r = 2.5.dp.toPx() * (0.4f + a)
            val sw = 1.5.dp.toPx()
            drawLine(color.copy(alpha = a), Offset(c.x - r * 2f, c.y), Offset(c.x + r * 2f, c.y), strokeWidth = sw)
            drawLine(color.copy(alpha = a), Offset(c.x, c.y - r * 2f), Offset(c.x, c.y + r * 2f), strokeWidth = sw)
            drawCircle(color.copy(alpha = a), r * 0.6f, c)
        }
    }
}

/** Kepala halaman Referral: hadiah melayang, cincin cahaya, bintang berkelip (isi sama dengan .ref-hero website). */
@Composable
fun GiftHero(pct: Int) {
    val t = rememberInfiniteTransition(label = "gift")
    val bob by t.animateFloat(-4f, 4f, infiniteRepeatable(tween(2200, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "bob")
    val wob by t.animateFloat(-5f, 5f, infiniteRepeatable(tween(2600, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "wob")
    val ring by t.animateFloat(0f, 1f, infiniteRepeatable(tween(2400, easing = LinearEasing)), label = "ring")
    Column(Modifier.fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(150.dp), contentAlignment = Alignment.Center) {
            Sparkles(Modifier.matchParentSizeCompat(), GM.Violet)
            repeat(2) { i ->
                Box(
                    Modifier.size(62.dp)
                        .graphicsLayer {
                            val ph = (ring + i * 0.5f) % 1f
                            val s = 1f + ph * 1.1f
                            scaleX = s; scaleY = s
                            alpha = (1f - ph) * 0.45f
                        }
                        .border(2.dp, GM.Violet, RoundedCornerShape(21.dp))
                )
            }
            Box(Modifier.graphicsLayer { translationY = bob.dp.toPx(); rotationZ = wob }) {
                Tile(Icons.Filled.CardGiftcard, GM.TileViolet, 62.dp)
            }
        }
        Text(
            "PROGRAM REFERRAL REWARD", fontSize = 23.sp, fontWeight = FontWeight.ExtraBold, color = GM.Ink,
            textAlign = TextAlign.Center, lineHeight = 26.sp,
        )
        Spacer(Modifier.height(10.dp))
        Text(
            "Dapatkan $pct% Bonus dari Setoran Teman!", fontSize = 16.5.sp, fontWeight = FontWeight.ExtraBold,
            color = GM.Violet, textAlign = TextAlign.Center, lineHeight = 22.sp,
        )
        Spacer(Modifier.height(6.dp))
        Text(
            "Bonus otomatis masuk ke saldo referral, lalu klaim ke saldo utama.", fontSize = 13.5.sp, color = GM.Mute,
            textAlign = TextAlign.Center,
        )
    }
}

// Box.matchParentSize hanya ada di BoxScope; versi ini memakai fillMaxWidth + height tetap agar aman dipakai di sini.
private fun Modifier.matchParentSizeCompat(): Modifier = this.size(150.dp)

/** Kartu langkah (.step di website): lencana nomor + judul tebal + keterangan. */
@Composable
fun StepCard(n: Int, title: String, text: String, modifier: Modifier = Modifier) {
    val shape = RoundedCornerShape(18.dp)
    Row(
        modifier.fillMaxWidth().clip(shape).background(GM.Soft).border(1.5.dp, GM.StepLine, shape)
            .padding(horizontal = 15.dp, vertical = 13.dp),
        verticalAlignment = Alignment.Top,
    ) {
        Box(
            Modifier.size(32.dp).clip(CircleShape)
                .background(Brush.linearGradient(listOf(Color(0xFFA78BFA), Color(0xFF7C3AED)))),
            contentAlignment = Alignment.Center,
        ) { Text(n.toString(), color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 14.sp) }
        Spacer(Modifier.width(12.dp))
        Column(Modifier.weight(1f)) {
            Text(title, fontWeight = FontWeight.ExtraBold, fontSize = 15.5.sp, color = GM.Ink)
            Text(text, color = GM.Mute, fontSize = 13.5.sp, lineHeight = 20.sp, modifier = Modifier.padding(top = 2.dp))
        }
    }
}

/** Kotak angka di tengah (.ref-box di website). */
@Composable
fun RefBox(label: String, vio: Boolean = false, modifier: Modifier = Modifier, content: @Composable ColumnScope.() -> Unit) {
    val shape = RoundedCornerShape(24.dp)
    Column(
        modifier.fillMaxWidth().clip(shape)
            .background(if (vio) GM.VioSoft else GM.Soft)
            .border(1.5.dp, if (vio) GM.VioLine else GM.SoftLine, shape)
            .padding(horizontal = 18.dp, vertical = 22.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            label.uppercase(), fontSize = 12.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 0.7.sp,
            color = GM.VioLabel, textAlign = TextAlign.Center,
        )
        content()
    }
}

@Composable
fun MoneyText(text: String, size: Int = 34) {
    Text(
        text, fontFamily = FontFamily.Monospace, fontWeight = FontWeight.ExtraBold, fontSize = size.sp, color = GM.Ink,
        modifier = Modifier.padding(top = 6.dp, bottom = 4.dp), textAlign = TextAlign.Center,
    )
}

/** Tombol aksi berikon: isi gradasi (fill) atau garis tepi (ghost). */
@Composable
fun ActionPill(
    icon: ImageVector, text: String, modifier: Modifier = Modifier,
    fill: Brush? = null, fg: Color = GM.Ink2, onClick: () -> Unit,
) {
    val shape = RoundedCornerShape(15.dp)
    val base = modifier.height(48.dp).clip(shape)
    val styled = if (fill != null) base.background(fill) else base.background(GM.Card).border(1.5.dp, GM.Line, shape)
    Row(
        styled.pressable(onClick).padding(horizontal = 14.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = androidx.compose.foundation.layout.Arrangement.Center,
    ) {
        Icon(icon, null, tint = fg, modifier = Modifier.size(18.dp))
        Spacer(Modifier.width(8.dp))
        Text(text, color = fg, fontWeight = FontWeight.Bold, fontSize = 14.sp, maxLines = 1)
    }
}

val VioGrad: Brush get() = Brush.linearGradient(listOf(Color(0xFF8B5CF6), Color(0xFF7C3AED), Color(0xFF6D28D9)))
val GreenGrad: Brush get() = Brush.linearGradient(listOf(Color(0xFF10B981), Color(0xFF059669)))
val BlueGrad: Brush get() = Brush.linearGradient(listOf(Color(0xFF38BDF8), Color(0xFF2563EB)))
