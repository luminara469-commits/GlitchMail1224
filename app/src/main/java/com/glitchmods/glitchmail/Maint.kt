package com.glitchmods.glitchmail

import android.os.SystemClock
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.Schedule
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import org.json.JSONObject
import java.util.Calendar
import java.util.TimeZone

/* =====================================================================
 * Maint.kt (v3.6.1) — tampilan maintenance yang sama dengan website (.mt):
 * kartu biru malam, cahaya berputar, percikan naik, roda gigi berputar + kunci pas bergoyang,
 * lencana berdenyut, garis hazard bergerak, hitung mundur Hari/Jam/Menit/Detik, dan estimasi selesai.
 * ===================================================================== */

private val BULAN = arrayOf("Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des")

/** Format sama dengan tgl() di website, zona WIB. */
fun tglWib(ts: Long): String {
    val c = Calendar.getInstance(TimeZone.getTimeZone("Asia/Jakarta"))
    c.timeInMillis = ts * 1000L
    return "%d %s %d, %02d:%02d".format(
        c.get(Calendar.DAY_OF_MONTH), BULAN[c.get(Calendar.MONTH)], c.get(Calendar.YEAR),
        c.get(Calendar.HOUR_OF_DAY), c.get(Calendar.MINUTE),
    )
}

/** **tebal** seperti rich() di website. */
private fun richText(s: String) = buildAnnotatedString {
    s.split("**").forEachIndexed { i, part ->
        if (i % 2 == 1) withStyle(SpanStyle(fontWeight = FontWeight.ExtraBold, color = Color.White)) { append(part) } else append(part)
    }
}

/** Panel dari JSON {title, message, until_ts, now_ts, countdown} (maintenance Stor, Setor Massal). */
@Composable
fun MaintPanelJson(j: JSONObject, modifier: Modifier = Modifier) {
    MaintPanel(
        title = j.optString("title"), message = j.optString("message"),
        untilTs = if (j.isNull("until_ts")) null else j.optLong("until_ts"),
        nowTs = j.optLong("now_ts"), countdown = j.optBoolean("countdown", true), modifier = modifier,
    )
}

@Composable
fun MaintPanel(
    title: String, message: String, untilTs: Long?, nowTs: Long, countdown: Boolean,
    modifier: Modifier = Modifier, onDone: (() -> Unit)? = null,
) {
    val shape = RoundedCornerShape(32.dp)
    val inf = rememberInfiniteTransition(label = "mt")
    val spin by inf.animateFloat(0f, 360f, infiniteRepeatable(tween(11000, easing = LinearEasing)), label = "mtspin")
    val g1 by inf.animateFloat(0f, 360f, infiniteRepeatable(tween(9000, easing = LinearEasing)), label = "g1")
    val g2 by inf.animateFloat(360f, 0f, infiniteRepeatable(tween(6000, easing = LinearEasing)), label = "g2")
    val g3 by inf.animateFloat(0f, 360f, infiniteRepeatable(tween(5000, easing = LinearEasing)), label = "g3")
    val glow by inf.animateFloat(0.55f, 1f, infiniteRepeatable(tween(2000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "glow")
    val wob by inf.animateFloat(-18f, 14f, infiniteRepeatable(tween(1300, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "wob")
    val wobY by inf.animateFloat(0f, -6f, infiniteRepeatable(tween(1300, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "woby")
    val sparkT by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(6000, easing = LinearEasing)), label = "spark")
    val stripe by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(1100, easing = LinearEasing)), label = "stripe")
    val ping by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(1800, easing = LinearEasing)), label = "ping")

    // hitung mundur memakai jam server: sisa = (selesai - sekarang_server) - waktu berjalan sejak data diterima
    val baseClock = remember(untilTs, nowTs) { SystemClock.elapsedRealtime() }
    var left by remember(untilTs, nowTs) { mutableStateOf(if (untilTs == null) 0L else (untilTs - nowTs).coerceAtLeast(0L)) }
    val doneCb by rememberUpdatedState(onDone)
    LaunchedEffect(untilTs, nowTs) {
        if (untilTs == null) return@LaunchedEffect
        while (true) {
            val el = (SystemClock.elapsedRealtime() - baseClock) / 1000L
            left = (untilTs - nowTs - el).coerceAtLeast(0L)
            if (left <= 0L) {
                delay(1500)
                doneCb?.invoke()
                break
            }
            delay(250)
        }
    }
    val showCd = countdown && untilTs != null

    Column(
        modifier.fillMaxWidth()
            .shadow(24.dp, shape, ambientColor = Color(0xFF1E3A8A).copy(alpha = 0.5f), spotColor = Color(0xFF1E3A8A).copy(alpha = 0.7f))
            .clip(shape)
            .background(Brush.linearGradient(listOf(Color(0xFF0B1F55), Color(0xFF1637A8), Color(0xFF4236C9)), start = Offset(0f, 0f), end = Offset(520f, 1250f)))
            .drawBehind {
                val w = size.width
                val h = size.height
                // cahaya kerucut berputar
                rotate(spin, pivot = Offset(w / 2f, h / 2f)) {
                    drawCircle(
                        Brush.sweepGradient(
                            0f to Color.Transparent, 0.55f to Color.Transparent,
                            0.70f to Color(0xFF7DB4FF).copy(alpha = 0.30f),
                            0.85f to Color.Transparent, 1f to Color.Transparent,
                            center = Offset(w / 2f, h / 2f),
                        ),
                        radius = size.maxDimension * 0.9f, center = Offset(w / 2f, h / 2f),
                    )
                }
                // cahaya biru berdenyut di atas
                val gc = Offset(w / 2f, 90.dp.toPx())
                val gr = 170.dp.toPx()
                drawCircle(Brush.radialGradient(listOf(Color(0xFF63A0FF).copy(alpha = 0.45f * glow), Color.Transparent), center = gc, radius = gr), radius = gr, center = gc)
                // percikan naik
                val xs = floatArrayOf(0.10f, 0.26f, 0.44f, 0.62f, 0.78f, 0.91f)
                val ph = floatArrayOf(0f, 0.30f, 0.53f, 0.15f, 0.43f, 0.70f)
                val rr = floatArrayOf(4f, 3f, 4f, 2.5f, 4f, 3f)
                for (i in xs.indices) {
                    val p = (sparkT + ph[i]) % 1f
                    val a = if (p < 0.15f) p / 0.15f * 0.9f else 0.9f * (1f - p) / 0.85f
                    val y = h + 10.dp.toPx() - p * 190.dp.toPx()
                    val r = rr[i].dp.toPx() * (0.6f + 0.5f * p)
                    val c = Offset(w * xs[i], y)
                    drawCircle(Color(0xFFFBBF24).copy(alpha = a * 0.35f), radius = r * 3f, center = c)
                    drawCircle(Color(0xFFFDE68A).copy(alpha = a), radius = r, center = c)
                }
            }
            .border(
                1.dp,
                Brush.linearGradient(listOf(Lux.Gold.copy(alpha = 0.75f), Color.White.copy(alpha = 0.06f), Lux.Gold.copy(alpha = 0.45f))),
                shape,
            )
            .padding(start = 20.dp, end = 20.dp, top = 34.dp, bottom = 28.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        // roda gigi + kunci pas
        Box(Modifier.size(170.dp, 118.dp)) {
            Icon(Icons.Filled.Settings, null, tint = Color.Black.copy(alpha = 0.25f), modifier = Modifier.offset(14.dp, 16.dp).size(78.dp).graphicsLayer { rotationZ = g1 })
            Icon(Icons.Filled.Settings, null, tint = Color.White.copy(alpha = 0.92f), modifier = Modifier.offset(14.dp, 10.dp).size(78.dp).graphicsLayer { rotationZ = g1 })
            Icon(Icons.Filled.Settings, null, tint = Color(0xFF93C5FD), modifier = Modifier.offset(86.dp, 2.dp).size(46.dp).graphicsLayer { rotationZ = g2 })
            Icon(Icons.Filled.Settings, null, tint = Color(0xFFC4B5FD), modifier = Modifier.offset(92.dp, 56.dp).size(34.dp).graphicsLayer { rotationZ = g3 })
            Box(
                Modifier.align(Alignment.BottomEnd).size(46.dp)
                    .graphicsLayer { rotationZ = wob; translationY = wobY * density; transformOrigin = androidx.compose.ui.graphics.TransformOrigin(0.3f, 0.8f) }
                    .shadow(10.dp, RoundedCornerShape(15.dp), ambientColor = Color(0xFFF59E0B), spotColor = Color(0xFFF59E0B))
                    .clip(RoundedCornerShape(15.dp))
                    .background(Brush.linearGradient(listOf(Color(0xFFFDE68A), Color(0xFFF59E0B)))),
                contentAlignment = Alignment.Center,
            ) { Icon(Icons.Filled.Build, null, tint = Color(0xFF78350F), modifier = Modifier.size(22.dp)) }
        }
        Spacer(Modifier.height(14.dp))
        // lencana
        Row(
            Modifier.clip(CircleShape).background(Color.White.copy(alpha = 0.14f)).border(1.dp, Color.White.copy(alpha = 0.26f), CircleShape)
                .padding(horizontal = 16.dp, vertical = 7.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(
                Modifier.size(10.dp).drawBehind {
                    drawCircle(Color(0xFFFBBF24).copy(alpha = 0.7f * (1f - ping)), radius = size.minDimension / 2f + 10.dp.toPx() * ping)
                    drawCircle(Color(0xFFFBBF24), radius = size.minDimension / 2f)
                }
            )
            Spacer(Modifier.width(10.dp))
            Text("SEDANG MAINTENANCE", color = Color.White, fontSize = 12.5.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 1.8.sp)
        }
        Spacer(Modifier.height(14.dp))
        Text(title, color = Color.White, fontSize = 21.sp, fontWeight = FontWeight.ExtraBold, textAlign = TextAlign.Center, lineHeight = 26.sp)
        Spacer(Modifier.height(8.dp))
        Text(
            richText(message), color = Color.White.copy(alpha = 0.86f), fontSize = 14.sp, lineHeight = 22.sp,
            textAlign = TextAlign.Center, modifier = Modifier.widthIn(max = 300.dp),
        )
        Spacer(Modifier.height(22.dp))
        // garis hazard bergerak
        Box(Modifier.widthIn(max = 300.dp).fillMaxWidth().clip(CircleShape).background(Color.White.copy(alpha = 0.12f)).padding(3.dp)) {
            Box(
                Modifier.fillMaxWidth().height(10.dp).clip(CircleShape).background(Color(0xFF1E293B))
                    .drawBehind {
                        val period = 28.dp.toPx()
                        val skew = 4.dp.toPx()
                        var x = -period * 2f + stripe * period
                        while (x < size.width + period) {
                            val p = Path().apply {
                                moveTo(x, 0f); lineTo(x + period / 2f, 0f)
                                lineTo(x + period / 2f - skew, size.height); lineTo(x - skew, size.height); close()
                            }
                            drawPath(p, Color(0xFFFBBF24))
                            x += period
                        }
                    },
            )
        }
        Spacer(Modifier.height(22.dp))

        val done = untilTs != null && left <= 0L
        if (showCd) {
            val d = left / 86400L
            val h = left % 86400L / 3600L
            val m = left % 3600L / 60L
            val s = left % 60L
            Row(Modifier.widthIn(max = 380.dp).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                CdBox("%02d".format(d), "Hari", done, Modifier.weight(1f))
                CdBox("%02d".format(h), "Jam", done, Modifier.weight(1f))
                CdBox("%02d".format(m), "Menit", done, Modifier.weight(1f))
                CdBox("%02d".format(s), "Detik", done, Modifier.weight(1f))
            }
            Spacer(Modifier.height(20.dp))
        }
        if (untilTs != null) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.Center) {
                Icon(Icons.Filled.Schedule, null, tint = Color.White.copy(alpha = 0.82f), modifier = Modifier.size(16.dp))
                Spacer(Modifier.width(8.dp))
                Text(
                    buildAnnotatedString {
                        append("Perkiraan selesai: ")
                        withStyle(SpanStyle(fontWeight = FontWeight.ExtraBold, color = Color.White)) { append(tglWib(untilTs) + " WIB") }
                    },
                    color = Color.White.copy(alpha = 0.82f), fontSize = 14.sp, textAlign = TextAlign.Center,
                )
            }
        } else {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.Center) {
                BounceDots(Color.White)
                Spacer(Modifier.width(9.dp))
                Text("Estimasi selesai belum ditentukan", color = Color.White.copy(alpha = 0.82f), fontSize = 14.sp)
            }
        }
    }
}

/** Satu kotak hitung mundur: kaca, angka monospasi yang "berputar" tiap berganti. */
@Composable
private fun CdBox(value: String, label: String, done: Boolean, modifier: Modifier) {
    val shape = RoundedCornerShape(20.dp)
    val a = remember(value) { Animatable(0f) }
    LaunchedEffect(value) { a.animateTo(1f, tween(450, easing = FastOutSlowInEasing)) }
    Column(
        modifier.clip(shape)
            .background(Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.18f), Color.White.copy(alpha = 0.08f))))
            .border(1.dp, Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.40f), Color.White.copy(alpha = 0.10f))), shape)
            .padding(top = 14.dp, bottom = 11.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            value, color = if (done) Color(0xFF86EFAC) else Color.White, fontSize = 30.sp, fontWeight = FontWeight.ExtraBold,
            fontFamily = FontFamily.Monospace, maxLines = 1,
            modifier = Modifier.graphicsLayer {
                val v = a.value
                alpha = 0.2f + 0.8f * v
                translationY = -(1f - v) * 0.35f * size.height
                rotationX = (1f - v) * 60f
                cameraDistance = 12f * density
            },
        )
        Spacer(Modifier.height(6.dp))
        Text(label.uppercase(), color = Color.White.copy(alpha = 0.70f), fontSize = 11.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.5.sp, maxLines = 1)
    }
}

@Composable
private fun BounceDots(color: Color) {
    val inf = rememberInfiniteTransition(label = "dots")
    val t by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(1200, easing = LinearEasing)), label = "dt")
    Row(horizontalArrangement = Arrangement.spacedBy(5.dp), verticalAlignment = Alignment.CenterVertically) {
        for (i in 0..2) {
            val p = ((t - i * 0.125f) + 1f) % 1f
            val up = if (p < 0.4f) kotlin.math.sin(p / 0.4f * Math.PI.toFloat()) else 0f
            Box(
                Modifier.size(8.dp).graphicsLayer { translationY = -6.dp.toPx() * up; alpha = 0.4f + 0.6f * up }
                    .clip(CircleShape).background(color)
            )
        }
    }
}

/** Layar maintenance penuh (kill switch aplikasi): sama dengan halaman maintenance website. */
@Composable
fun MaintenanceFullScreen(s: ServerState, onRetry: () -> Unit) {
    Column(
        Modifier.fillMaxSize().systemBarsPadding().verticalScroll(rememberScrollState()).padding(18.dp),
        verticalArrangement = Arrangement.Center, horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Box(Modifier.rise(0)) {
            MaintPanel(
                title = s.title.ifBlank { "Aplikasi sedang maintenance" },
                message = s.message.ifBlank { "Aplikasi sementara dinonaktifkan dan akan dibuka kembali segera." },
                untilTs = s.untilTs, nowTs = s.nowTs, countdown = s.countdown, onDone = onRetry,
            )
        }
        Spacer(Modifier.height(18.dp))
        Box(Modifier.rise(2)) { GButton("Cek lagi", onClick = onRetry) }
        Spacer(Modifier.height(10.dp))
        Text(
            "Aplikasi akan terbuka otomatis begitu maintenance selesai.", color = GM.Mute, fontSize = 12.sp,
            textAlign = TextAlign.Center, modifier = Modifier.rise(3),
        )
    }
}
