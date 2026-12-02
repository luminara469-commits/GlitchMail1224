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
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Email
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

/**
 * Layar loading masuk: logo memantul dengan cincin berputar, partikel naik, judul muncul huruf demi huruf,
 * dan bar bergerak. Dipakai saat aplikasi dibuka dan setiap kali aplikasi memuat ulang dari server.
 */
@Composable
fun IntroSplash() {
    val inf = rememberInfiniteTransition(label = "intro")
    val spin by inf.animateFloat(0f, 360f, infiniteRepeatable(tween(7000, easing = LinearEasing)), label = "spin")
    val spinR by inf.animateFloat(360f, 0f, infiniteRepeatable(tween(5200, easing = LinearEasing)), label = "spinr")
    val pulse by inf.animateFloat(0.85f, 1.15f, infiniteRepeatable(tween(1800, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "pulse")
    val bob by inf.animateFloat(-8f, 8f, infiniteRepeatable(tween(2200, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "bob")
    val wig by inf.animateFloat(-7f, 7f, infiniteRepeatable(tween(1100, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "wig")
    val drift by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(9000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "drift")
    val rising by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(7000, easing = LinearEasing)), label = "rising")
    val sweep by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(1200, easing = FastOutSlowInEasing)), label = "sweep")
    val dots by inf.animateFloat(0f, 4f, infiniteRepeatable(tween(1400, easing = LinearEasing)), label = "dots")
    val pop = remember { Animatable(0f) }
    LaunchedEffect(Unit) { pop.animateTo(1f, spring(dampingRatio = 0.45f, stiffness = 170f)) }

    Box(
        Modifier.fillMaxSize().background(
            Brush.radialGradient(
                listOf(Color(0xFF2F3FB0), Color(0xFF161C66), Color(0xFF070A26)),
                center = Offset(540f, 500f), radius = 1900f,
            )
        ),
        contentAlignment = Alignment.Center,
    ) {
        // Latar: dua cahaya besar yang melayang + partikel naik pelan
        Canvas(Modifier.fillMaxSize()) {
            val w = size.width
            val h = size.height
            val r1 = size.maxDimension * 0.6f
            val c1 = Offset(w * (0.05f + 0.25f * drift), h * (0.1f + 0.12f * drift))
            drawCircle(
                Brush.radialGradient(listOf(Color(0xFF38BDF8).copy(alpha = 0.5f), Color(0xFF38BDF8).copy(alpha = 0f)), center = c1, radius = r1),
                radius = r1, center = c1,
            )
            val c2 = Offset(w * (0.95f - 0.25f * drift), h * (0.92f - 0.12f * drift))
            drawCircle(
                Brush.radialGradient(listOf(Color(0xFFA855F7).copy(alpha = 0.5f), Color(0xFFA855F7).copy(alpha = 0f)), center = c2, radius = r1),
                radius = r1, center = c2,
            )
            for (i in 0 until 16) {
                val seed = (i * 0.6180339f) % 1f
                val speed = 0.55f + (i % 5) * 0.12f
                val phase = (rising * speed + seed) % 1f
                val x = w * ((seed * 7.3f) % 1f)
                val y = h * (1.05f - phase * 1.1f)
                val a = (if (phase < 0.2f) phase / 0.2f else 1f - (phase - 0.2f) / 0.8f).coerceIn(0f, 1f) * 0.6f
                drawCircle(Color.White.copy(alpha = a), radius = (1.5f + (i % 4)).dp.toPx(), center = Offset(x, y))
            }
        }

        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Box(Modifier.size(190.dp), contentAlignment = Alignment.Center) {
                Canvas(Modifier.fillMaxSize()) {
                    val c = center
                    val r = size.minDimension / 2f
                    // cahaya denyut di belakang logo
                    val gr = r * 0.62f * pulse
                    drawCircle(
                        Brush.radialGradient(listOf(Color(0xFF6366F1).copy(alpha = 0.75f), Color(0xFF6366F1).copy(alpha = 0f)), center = c, radius = gr),
                        radius = gr, center = c,
                    )
                    // cincin luar: putus-putus, berputar searah jarum jam
                    rotate(spin, c) {
                        drawCircle(
                            Color.White.copy(alpha = 0.26f), radius = r - 3.dp.toPx(), center = c,
                            style = Stroke(2.dp.toPx(), pathEffect = PathEffect.dashPathEffect(floatArrayOf(14f, 12f))),
                        )
                        drawCircle(Color(0xFF7DD3FC).copy(alpha = 0.35f), radius = 9.dp.toPx(), center = Offset(c.x, c.y - r + 3.dp.toPx()))
                        drawCircle(Color(0xFF7DD3FC), radius = 5.dp.toPx(), center = Offset(c.x, c.y - r + 3.dp.toPx()))
                    }
                    // cincin dalam: berputar berlawanan arah
                    val r2 = r - 24.dp.toPx()
                    rotate(spinR, c) {
                        drawCircle(Color.White.copy(alpha = 0.14f), radius = r2, center = c, style = Stroke(2.dp.toPx()))
                        drawCircle(Color(0xFFF0ABFC).copy(alpha = 0.35f), radius = 8.dp.toPx(), center = Offset(c.x, c.y - r2))
                        drawCircle(Color(0xFFF0ABFC), radius = 4.5.dp.toPx(), center = Offset(c.x, c.y - r2))
                    }
                }
                Box(
                    Modifier.size(98.dp)
                        .graphicsLayer {
                            val p = pop.value
                            scaleX = p; scaleY = p
                            rotationZ = (1f - p) * -18f
                            alpha = p.coerceIn(0f, 1f)
                            translationY = bob.dp.toPx()
                        }
                        .clip(RoundedCornerShape(30.dp)).background(GM.Grad),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(Icons.Filled.Email, null, tint = Color.White, modifier = Modifier.size(44.dp).graphicsLayer { rotationZ = wig })
                }
            }
            Spacer(Modifier.height(22.dp))
            // Judul muncul huruf demi huruf
            Row(horizontalArrangement = Arrangement.Center, verticalAlignment = Alignment.CenterVertically) {
                "Glitch Mail".forEachIndexed { i, ch ->
                    val a = remember { Animatable(0f) }
                    LaunchedEffect(Unit) {
                        delay(520L + i * 55L)
                        a.animateTo(1f, spring(dampingRatio = 0.5f, stiffness = 300f))
                    }
                    if (ch == ' ') {
                        Spacer(Modifier.width(9.dp))
                    } else {
                        Text(
                            ch.toString(), color = Color.White, fontSize = 28.sp, fontWeight = FontWeight.ExtraBold,
                            modifier = Modifier.graphicsLayer {
                                alpha = a.value.coerceIn(0f, 1f)
                                translationY = (1f - a.value) * 46f
                                scaleX = 0.7f + 0.3f * a.value; scaleY = 0.7f + 0.3f * a.value
                            },
                        )
                    }
                }
            }
            Spacer(Modifier.height(6.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text("Menyiapkan panel", color = Color.White.copy(alpha = 0.72f), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                Box(Modifier.width(18.dp)) {
                    Text(".".repeat(dots.toInt().coerceIn(0, 3)), color = Color.White.copy(alpha = 0.72f), fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                }
            }
            Spacer(Modifier.height(18.dp))
            Canvas(Modifier.width(220.dp).height(5.dp).clip(CircleShape)) {
                drawRect(Color.White.copy(alpha = 0.14f))
                val seg = size.width * 0.46f
                val x = -seg + (size.width + seg) * sweep
                drawRoundRect(
                    Brush.horizontalGradient(listOf(Color(0xFF38BDF8), Color(0xFFA855F7), Color(0xFFF59E0B)), startX = x, endX = x + seg),
                    topLeft = Offset(x, 0f), size = Size(seg, size.height), cornerRadius = CornerRadius(size.height / 2f),
                )
            }
        }
    }
}

/** Latar "aurora": tiga cahaya lembut yang melayang pelan di belakang layar masuk/daftar. */
@Composable
fun AuroraBackground(modifier: Modifier = Modifier) {
    val inf = rememberInfiniteTransition(label = "aurora")
    val a by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(11000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "a")
    val b by inf.animateFloat(1f, 0f, infiniteRepeatable(tween(14000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "b")
    val k = if (GM.dark) 0.22f else 0.32f
    Canvas(modifier.fillMaxSize()) {
        val w = size.width
        val h = size.height
        val r = size.maxDimension * 0.55f
        fun blob(c: Offset, col: Color) {
            drawCircle(Brush.radialGradient(listOf(col.copy(alpha = k), col.copy(alpha = 0f)), center = c, radius = r), radius = r, center = c)
        }
        blob(Offset(w * (0.0f + 0.3f * a), h * (0.05f + 0.15f * b)), Color(0xFF60A5FA))
        blob(Offset(w * (1.0f - 0.3f * b), h * (0.95f - 0.15f * a)), Color(0xFFA78BFA))
        blob(Offset(w * (0.9f - 0.4f * a), h * (0.35f + 0.2f * b)), Color(0xFF38BDF8))
    }
}

/** Logo kotak gradasi yang melayang pelan dengan cincin denyut (layar masuk, daftar, lupa password). */
@Composable
fun FloatingLogo(size: Dp = 72.dp) {
    val inf = rememberInfiniteTransition(label = "flogo")
    val bob by inf.animateFloat(-5f, 5f, infiniteRepeatable(tween(1900, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "fbob")
    val ring by inf.animateFloat(1f, 1.5f, infiniteRepeatable(tween(1900, easing = LinearEasing)), label = "fring")
    val ringA by inf.animateFloat(0.35f, 0f, infiniteRepeatable(tween(1900, easing = LinearEasing)), label = "fringa")
    val wig by inf.animateFloat(-6f, 6f, infiniteRepeatable(tween(1300, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "fwig")
    Box(contentAlignment = Alignment.Center) {
        Box(
            Modifier.size(size).graphicsLayer { scaleX = ring; scaleY = ring; alpha = ringA }
                .clip(RoundedCornerShape(size / 3)).background(GM.Brand)
        )
        Box(
            Modifier.rise(0).size(size).graphicsLayer { translationY = bob.dp.toPx() }
                .clip(RoundedCornerShape(size / 3)).background(GM.Grad),
            contentAlignment = Alignment.Center,
        ) {
            Icon(Icons.Filled.Email, null, tint = Color.White, modifier = Modifier.size(size * 0.47f).graphicsLayer { rotationZ = wig })
        }
    }
}

/** Bar kemajuan tipis di atas layar (menggantikan bar biru standar) saat aplikasi memuat data. */
@Composable
fun TopProgress(modifier: Modifier = Modifier) {
    val inf = rememberInfiniteTransition(label = "topprog")
    val x by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(1100, easing = FastOutSlowInEasing)), label = "topprogx")
    Canvas(modifier.fillMaxWidth().height(3.dp)) {
        val seg = size.width * 0.42f
        val start = -seg + (size.width + seg) * x
        drawRect(
            Brush.horizontalGradient(listOf(Color(0xFF38BDF8), Color(0xFF6366F1), Color(0xFFA855F7)), startX = start, endX = start + seg),
            topLeft = Offset(start, 0f), size = Size(seg, size.height),
        )
    }
}

/** Cincin + percikan yang meledak keluar saat dialog sukses muncul. */
@Composable
fun SuccessBurst(color: Color, modifier: Modifier = Modifier) {
    val p = remember { Animatable(0f) }
    LaunchedEffect(Unit) { p.animateTo(1f, tween(1000, easing = FastOutSlowInEasing)) }
    Canvas(modifier) {
        val c = center
        val maxR = size.minDimension / 2f
        val t = p.value
        drawCircle(
            color.copy(alpha = ((1f - t) * 0.55f).coerceIn(0f, 1f)),
            radius = maxR * (0.4f + 0.6f * t), center = c, style = Stroke(3.dp.toPx()),
        )
        for (i in 0 until 12) {
            val ang = (2.0 * PI / 12.0).toFloat() * i
            val d = maxR * (0.45f + 0.55f * t)
            drawCircle(
                color.copy(alpha = ((1f - t) * 0.9f).coerceIn(0f, 1f)),
                radius = 1.5.dp.toPx() + 3.dp.toPx() * (1f - t),
                center = Offset(c.x + cos(ang) * d, c.y + sin(ang) * d),
            )
        }
    }
}

/** Goyang kiri-kanan setiap kali [key] berubah (mis. pesan error login muncul). */
fun Modifier.shake(key: Any?): Modifier = composed {
    val a = remember { Animatable(0f) }
    LaunchedEffect(key) {
        if (key != null) {
            a.snapTo(0f)
            a.animateTo(1f, tween(480, easing = LinearEasing))
        }
    }
    this.graphicsLayer { translationX = sin(a.value * 6f * PI.toFloat()) * (1f - a.value) * 22f }
}

/** Muncul dengan membesar + memudar (dialog, kartu). */
fun Modifier.popIn(delayMs: Long = 0L): Modifier = composed {
    val a = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        if (delayMs > 0) delay(delayMs)
        a.animateTo(1f, spring(dampingRatio = 0.6f, stiffness = 320f))
    }
    this.graphicsLayer {
        val s = 0.86f + 0.14f * a.value
        scaleX = s; scaleY = s
        alpha = a.value.coerceIn(0f, 1f)
    }
}
