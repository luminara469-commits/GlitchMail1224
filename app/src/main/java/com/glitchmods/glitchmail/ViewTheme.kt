package com.glitchmods.glitchmail

import androidx.compose.foundation.clickable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CardGiftcard
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Group
import androidx.compose.material.icons.filled.Link
import androidx.compose.material.icons.filled.PersonAdd
import androidx.compose.material3.Icon
import androidx.compose.runtime.getValue
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.nativeCanvas
import androidx.compose.ui.graphics.drawscope.drawIntoCanvas
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

/** Ganti Tampilan (Owner/Admin/Reseller/Member), sama dengan geser tampilan di website. */
@Composable
fun ViewSwitchDialog(vm: AppViewModel, views: List<String>, current: String, onDismiss: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Ganti Tampilan", fontWeight = FontWeight.ExtraBold) },
        text = {
            Column {
                Text("Menu dan fitur mengikuti tampilan yang dipilih, sama seperti di website.", color = GM.Mute, fontSize = 12.sp)
                Spacer(Modifier.height(8.dp))
                views.forEach { v ->
                    Row(
                        Modifier.fillMaxWidth().clickable { onDismiss(); if (v != current) vm.switchView(v) },
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        RadioButton(selected = v == current, onClick = { onDismiss(); if (v != current) vm.switchView(v) })
                        Text(v.replaceFirstChar { it.uppercase() }, color = GM.Ink, fontSize = 15.sp)
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Tutup") } },
    )
}

/** Mode gelap: otomatis (ikut sistem), gelap, atau terang. */
@Composable
fun ThemeDialog(vm: AppViewModel, onDismiss: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Tema", fontWeight = FontWeight.ExtraBold) },
        text = {
            Column {
                listOf("auto" to "Otomatis (ikut sistem)", "dark" to "Gelap", "light" to "Terang").forEach { (k, l) ->
                    Row(Modifier.fillMaxWidth().clickable { vm.setTheme(k); onDismiss() }, verticalAlignment = Alignment.CenterVertically) {
                        RadioButton(selected = vm.themeMode == k, onClick = { vm.setTheme(k); onDismiss() })
                        Text(l, color = GM.Ink, fontSize = 15.sp)
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Tutup") } },
    )
}

/**
 * Popup sambutan referral setelah login (sekali per login) — sama dengan popup website:
 * robot Glitch Mail beranimasi (melayang, berkedip, melambai, antena berdenyut), tag PROGRAM REFERRAL,
 * judul, penjelasan bonus, 3 langkah, tombol "Ajak Teman Sekarang" dan "Nanti saja".
 */
@Composable
fun WelcomeDialog(vm: AppViewModel) {
    val pct = vm.home?.optJSONObject("welcome")?.optInt("percent") ?: 50
    Dialog(
        onDismissRequest = { vm.dismissWelcome() },
        properties = DialogProperties(usePlatformDefaultWidth = false),
    ) {
        Box(Modifier.fillMaxWidth().padding(horizontal = 22.dp), contentAlignment = Alignment.Center) {
            Column(
                Modifier.widthIn(max = 380.dp).fillMaxWidth()
                    .clip(RoundedCornerShape(28.dp)).background(GM.Card)
                    .verticalScroll(rememberScrollState()),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.TopCenter) {
                    RobotHero(Modifier.fillMaxWidth().padding(top = 20.dp))
                    Box(
                        Modifier.align(Alignment.TopEnd).padding(12.dp).size(36.dp).clip(CircleShape)
                            .background(GM.Bg).clickable { vm.dismissWelcome() },
                        contentAlignment = Alignment.Center,
                    ) { Icon(Icons.Filled.Close, "Tutup", tint = GM.Mute, modifier = Modifier.size(18.dp)) }
                }
                Column(Modifier.padding(start = 20.dp, end = 20.dp, bottom = 20.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                    Row(
                        Modifier.clip(RoundedCornerShape(50)).background(if (GM.dark) Color(0xFF16284A) else Color(0xFFEEF4FF))
                            .border(1.5.dp, if (GM.dark) Color(0xFF24407A) else Color(0xFFD3E2FF), RoundedCornerShape(50))
                            .padding(horizontal = 14.dp, vertical = 7.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                    ) {
                        Icon(Icons.Filled.Group, null, tint = GM.Brand, modifier = Modifier.size(15.dp))
                        Text("PROGRAM REFERRAL", color = GM.Brand, fontSize = 12.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 0.7.sp)
                    }
                    Spacer(Modifier.height(12.dp))
                    Text("Ajak Teman, Dapat Bonus \u2728", color = GM.Ink, fontSize = 21.sp, fontWeight = FontWeight.ExtraBold, textAlign = TextAlign.Center)
                    Spacer(Modifier.height(6.dp))
                    Text("Undang teman lewat link referral kamu", color = GM.Brand, fontSize = 15.sp, fontWeight = FontWeight.ExtraBold, textAlign = TextAlign.Center)
                    Spacer(Modifier.height(8.dp))
                    Text(
                        buildAnnotatedString {
                            append("Saat stor Gmail temanmu di-ACC dan memenuhi syarat referral, bonus ")
                            withStyle(SpanStyle(fontWeight = FontWeight.ExtraBold, color = GM.Ink)) { append("$pct%") }
                            append(" otomatis masuk ke saldo referral kamu.")
                        },
                        color = GM.Mute, fontSize = 13.sp, lineHeight = 21.sp, textAlign = TextAlign.Center,
                    )
                    Spacer(Modifier.height(16.dp))
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        WelcomeStep(Icons.Filled.Link, "Bagikan Link", Color(0xFF3B82F6), Modifier.weight(1f))
                        WelcomeStep(Icons.Filled.PersonAdd, "Teman Daftar", Color(0xFF9333EA), Modifier.weight(1f))
                        WelcomeStep(Icons.Filled.CardGiftcard, "Dapat Bonus", Color(0xFF059669), Modifier.weight(1f))
                    }
                    Spacer(Modifier.height(16.dp))
                    GButton("Ajak Teman Sekarang", color = GM.Violet) { vm.dismissWelcome(); vm.open(Route.Referral) }
                    Spacer(Modifier.height(4.dp))
                    TextButton(onClick = { vm.dismissWelcome() }) { Text("Nanti saja", color = GM.Mute, fontWeight = FontWeight.SemiBold) }
                }
            }
        }
    }
}

@Composable
private fun WelcomeStep(icon: ImageVector, label: String, tint: Color, modifier: Modifier) {
    Column(
        modifier.clip(RoundedCornerShape(16.dp)).background(GM.Card)
            .border(1.5.dp, GM.Line, RoundedCornerShape(16.dp)).padding(vertical = 12.dp, horizontal = 4.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(7.dp),
    ) {
        Icon(icon, null, tint = tint, modifier = Modifier.size(20.dp))
        Text(label, color = GM.Ink2, fontSize = 11.5.sp, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center, maxLines = 1)
    }
}

/** Robot Glitch Mail (gambar yang sama dengan SVG di website) + titik-titik melayang di sekelilingnya. */
@Composable
private fun RobotHero(modifier: Modifier = Modifier) {
    val inf = rememberInfiniteTransition(label = "robot")
    val bob by inf.animateFloat(0f, -9f, infiniteRepeatable(tween(1700, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "bob")
    val ant by inf.animateFloat(1f, 0.3f, infiniteRepeatable(tween(800, easing = LinearEasing), RepeatMode.Reverse), label = "ant")
    val arm by inf.animateFloat(0f, -5f, infiniteRepeatable(tween(1100, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "arm")
    val arm2 by inf.animateFloat(-5f, 0f, infiniteRepeatable(tween(1100, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "arm2")
    val drift by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(4000, easing = FastOutSlowInEasing), RepeatMode.Reverse), label = "drift")
    // kedip: 0..1 selama 4,5 detik, mata menutup sebentar di sekitar 96%
    val blinkT by inf.animateFloat(0f, 1f, infiniteRepeatable(tween(4500, easing = LinearEasing)), label = "blink")
    val eyeScale = if (blinkT in 0.94f..0.98f) 0.1f else 1f
    val dark = GM.dark
    val bgGlow = if (dark) Color(0xFF16284A) else Color(0xFFE8F0FF)

    Box(modifier.height(176.dp), contentAlignment = Alignment.Center) {
        Canvas(Modifier.fillMaxSize()) {
            val u = size.height / 170f           // 1 satuan SVG = u piksel
            val ox = (size.width - 200f * u) / 2f // tengah horizontal
            fun X(v: Float) = ox + v * u
            fun Y(v: Float) = v * u + bob.dp.toPx()
            fun S(v: Float) = v * u

            // cahaya lembut di belakang robot
            drawCircle(Brush.radialGradient(listOf(bgGlow, Color.Transparent), center = Offset(size.width / 2f, size.height * 0.62f), radius = size.width * 0.45f),
                radius = size.width * 0.45f, center = Offset(size.width / 2f, size.height * 0.62f))

            // titik melayang (b1..b4)
            fun bead(fx: Float, fy: Float, r: Float, c: Color, ph: Float) {
                val t = ((drift + ph) % 1f)
                val a = 0.35f + 0.65f * (if (t < 0.5f) t * 2f else (1f - t) * 2f)
                drawCircle(c.copy(alpha = a), r, Offset(size.width * fx + 4.dp.toPx() * t, size.height * fy - 12.dp.toPx() * t))
            }
            bead(0.12f, 0.36f, 4.5.dp.toPx(), Color(0xFF3B8BFF), 0f)
            bead(0.86f, 0.58f, 4.5.dp.toPx(), Color(0xFF7C3AED), 0.25f)
            bead(0.22f, 0.72f, 3.dp.toPx(), Color(0xFF3B8BFF), 0.5f)
            bead(0.76f, 0.22f, 3.dp.toPx(), Color(0xFFF59E0B), 0.15f)

            val edge = if (dark) Color(0xFF3A4A70) else Color(0xFFCFDCF5)
            val white = if (dark) Color(0xFFE6EEFF) else Color.White
            val head = Brush.linearGradient(
                listOf(Color.White, Color(0xFFDBE8FF)),
                start = Offset(X(58f), Y(24f)), end = Offset(X(142f), Y(86f)),
            )
            val soft = if (dark) Color(0xFF9DB8E8) else Color(0xFFDBE8FF)

            // antena
            drawLine(Color(0xFFB9C8E8), Offset(X(100f), Y(6f)), Offset(X(100f), Y(24f)), strokeWidth = S(4f), cap = StrokeCap.Round)
            drawCircle(Color(0xFF3B8BFF).copy(alpha = ant), S(5f), Offset(X(100f), Y(6f)))
            // kepala
            drawRoundRect(head, Offset(X(58f), Y(24f)), Size(S(84f), S(62f)), CornerRadius(S(26f)))
            drawRoundRect(edge, Offset(X(58f), Y(24f)), Size(S(84f), S(62f)), CornerRadius(S(26f)), style = Stroke(S(3f)))
            // telinga
            drawRoundRect(soft, Offset(X(48f), Y(44f)), Size(S(10f), S(22f)), CornerRadius(S(5f)))
            drawRoundRect(soft, Offset(X(142f), Y(44f)), Size(S(10f), S(22f)), CornerRadius(S(5f)))
            drawRoundRect(edge, Offset(X(48f), Y(44f)), Size(S(10f), S(22f)), CornerRadius(S(5f)), style = Stroke(S(2f)))
            drawRoundRect(edge, Offset(X(142f), Y(44f)), Size(S(10f), S(22f)), CornerRadius(S(5f)), style = Stroke(S(2f)))
            // mata (berkedip)
            val eyeR = S(7f)
            for (cx in listOf(82f, 118f)) {
                drawOval(Color(0xFF2F7FF0), Offset(X(cx) - eyeR, Y(54f) - eyeR * eyeScale), Size(eyeR * 2, eyeR * 2 * eyeScale))
            }
            // mulut
            val mouth = Path().apply { moveTo(X(90f), Y(70f)); quadraticBezierTo(X(100f), Y(77f), X(110f), Y(70f)) }
            drawPath(mouth, Color(0xFF7A8FB8), style = Stroke(S(3.5f), cap = StrokeCap.Round))
            // badan
            drawRoundRect(white, Offset(X(36f), Y(92f)), Size(S(128f), S(52f)), CornerRadius(S(22f)))
            drawRoundRect(edge, Offset(X(36f), Y(92f)), Size(S(128f), S(52f)), CornerRadius(S(22f)), style = Stroke(S(3f)))
            // kotak logo surat
            drawRoundRect(
                Brush.linearGradient(listOf(Color(0xFF3B8BFF), Color(0xFF4B47DC)), start = Offset(X(48f), Y(102f)), end = Offset(X(80f), Y(134f))),
                Offset(X(48f), Y(102f)), Size(S(32f), S(32f)), CornerRadius(S(10f)),
            )
            val env = Path().apply {
                moveTo(X(55f), Y(113f)); lineTo(X(73f), Y(113f)); lineTo(X(73f), Y(123f))
                quadraticBezierTo(X(73f), Y(125f), X(71f), Y(125f)); lineTo(X(57f), Y(125f))
                quadraticBezierTo(X(55f), Y(125f), X(55f), Y(123f)); close()
                moveTo(X(55f), Y(113f)); lineTo(X(64f), Y(119f)); lineTo(X(73f), Y(113f))
            }
            drawPath(env, Color.White, style = Stroke(S(2.4f), join = StrokeJoin.Round))
            // tulisan "Glitch Mail" di badan
            drawIntoCanvas { cv ->
                val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG).apply {
                    color = if (dark) 0xFF0B1220.toInt() else 0xFF0F172A.toInt()
                    textSize = S(13.5f)
                    typeface = android.graphics.Typeface.create(android.graphics.Typeface.DEFAULT, android.graphics.Typeface.BOLD)
                }
                cv.nativeCanvas.drawText("Glitch Mail", X(86f), Y(123f), paint)
            }
            // tangan (melambai bergantian)
            drawCircle(white, S(9f), Offset(X(34f), Y(100f) + arm.dp.toPx()))
            drawCircle(edge, S(9f), Offset(X(34f), Y(100f) + arm.dp.toPx()), style = Stroke(S(3f)))
            drawCircle(white, S(9f), Offset(X(166f), Y(100f) + arm2.dp.toPx()))
            drawCircle(edge, S(9f), Offset(X(166f), Y(100f) + arm2.dp.toPx()), style = Stroke(S(3f)))
            // kaki
            drawRoundRect(soft, Offset(X(62f), Y(144f)), Size(S(22f), S(18f)), CornerRadius(S(9f)))
            drawRoundRect(soft, Offset(X(116f), Y(144f)), Size(S(22f), S(18f)), CornerRadius(S(9f)))
            drawRoundRect(edge, Offset(X(62f), Y(144f)), Size(S(22f), S(18f)), CornerRadius(S(9f)), style = Stroke(S(3f)))
            drawRoundRect(edge, Offset(X(116f), Y(144f)), Size(S(22f), S(18f)), CornerRadius(S(9f)), style = Stroke(S(3f)))
        }
    }
}
