package com.glitchmods.glitchmail

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

/* =====================================================================
 * Lux.kt (v3.6.0) — tampilan "mewah": ikon kaca berkilau, kartu bercahaya, aksen emas,
 * latar bercahaya. Hanya tampilan; tidak mengubah data/API.
 * ===================================================================== */

object Lux {
    /** Emas champagne untuk aksen (garis, lencana, bingkai). */
    val Gold get() = if (GM.dark) Color(0xFFF6D06F) else Color(0xFFE9B949)
    val GoldDeep get() = if (GM.dark) Color(0xFFE0A526) else Color(0xFFC98A12)
    val GoldBrush: Brush get() = Brush.horizontalGradient(listOf(Color(0xFFF8DF8E), Color(0xFFE9B949), Color(0xFFC98A12)))
    val GoldDiag: Brush get() = Brush.linearGradient(listOf(Color(0xFFFBE9A6), Color(0xFFE9B949), Color(0xFFB87A0C)))
    val GoldVert: Brush get() = Brush.verticalGradient(listOf(Color(0xFFF8DF8E), Color(0xFFC98A12)))

    /** Gradasi malam kerajaan (biru tua → biru kerajaan → ungu) untuk kartu saldo. */
    val Night = listOf(Color(0xFF0A1544), Color(0xFF1B3BB8), Color(0xFF5A3FD8))
}

/**
 * Ikon menu kaca berwarna: gradasi penuh, kilap di bagian atas, tepi cahaya, bayangan berwarna,
 * ikon putih dengan bayangan halus, dan satu kilau yang melintas.
 */
@Composable
fun LuxTile(icon: ImageVector, c: Pair<Color, Color>, tileSize: Dp) {
    val pop = remember { Animatable(0.55f) }
    LaunchedEffect(Unit) { pop.animateTo(1f, spring(dampingRatio = 0.45f, stiffness = 380f)) }
    val radius = tileSize * 0.32f
    val shape = RoundedCornerShape(radius)
    val top = lerp(c.second, Color.White, 0.22f)
    val bottom = lerp(c.second, Color.Black, 0.20f)
    Box(
        Modifier.size(tileSize)
            .graphicsLayer { scaleX = pop.value; scaleY = pop.value }
            .shadow(tileSize * 0.2f, shape, ambientColor = c.second.copy(alpha = 0.55f), spotColor = c.second.copy(alpha = 0.60f))
            .clip(shape)
            .background(Brush.linearGradient(listOf(top, bottom)))
            .drawBehind {
                val h = this.size.height * 0.55f
                drawRoundRect(
                    Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.38f), Color.White.copy(alpha = 0f)), startY = 0f, endY = h),
                    size = Size(this.size.width, h),
                    cornerRadius = CornerRadius(radius.toPx()),
                )
            }
            .border(1.dp, Brush.verticalGradient(listOf(Color.White.copy(alpha = 0.70f), Color.White.copy(alpha = 0.06f))), shape)
            .shineOnce(500L, 900),
        contentAlignment = Alignment.Center,
    ) {
        Icon(icon, null, tint = Color.Black.copy(alpha = 0.22f), modifier = Modifier.size(tileSize * 0.5f).offset(y = 1.5.dp))
        Icon(icon, null, tint = Color.White, modifier = Modifier.size(tileSize * 0.5f))
    }
}

/** Bayangan kartu berwarna biru lembut (menggantikan garis datar). */
fun Modifier.luxCard(): Modifier = this.shadow(
    10.dp, RoundedCornerShape(24.dp),
    ambientColor = GM.Brand.copy(alpha = 0.18f), spotColor = GM.Brand.copy(alpha = 0.24f),
)

/** Cahaya biru, ungu, dan emas yang lembut di latar halaman. */
fun Modifier.luxAmbient(): Modifier = this.drawBehind {
    val a = if (GM.dark) 0.22f else 0.16f
    val w = this.size.width
    val h = this.size.height
    val c1 = Offset(w * 0.10f, 0f)
    val c2 = Offset(w * 0.95f, h * 0.28f)
    val c3 = Offset(w * 0.05f, h * 0.85f)
    drawCircle(Brush.radialGradient(listOf(Color(0xFF3B8BFF).copy(alpha = a), Color.Transparent), center = c1, radius = w * 0.85f), radius = w * 0.85f, center = c1)
    drawCircle(Brush.radialGradient(listOf(Color(0xFF9B5CF6).copy(alpha = a * 0.9f), Color.Transparent), center = c2, radius = w * 0.7f), radius = w * 0.7f, center = c2)
    drawCircle(Brush.radialGradient(listOf(Color(0xFFE9B949).copy(alpha = a * 0.6f), Color.Transparent), center = c3, radius = w * 0.6f), radius = w * 0.6f, center = c3)
}

/** Judul bagian dengan garis emas di kiri. */
@Composable
fun LuxSectionTitle(text: String) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.width(4.dp).height(17.dp).clip(CircleShape).background(Lux.GoldVert))
        Spacer(Modifier.width(9.dp))
        Text(text, fontWeight = FontWeight.ExtraBold, fontSize = 16.sp, color = GM.Ink)
    }
}

/** Tombol bulat kaca kecil (di atas kartu saldo gelap). */
@Composable
fun GlassIconButton(icon: ImageVector, desc: String, onClick: () -> Unit) {
    Box(
        Modifier.size(34.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.12f))
            .border(1.dp, Color.White.copy(alpha = 0.28f), CircleShape).pressable(onClick),
        contentAlignment = Alignment.Center,
    ) { Icon(icon, desc, tint = Color.White, modifier = Modifier.size(18.dp)) }
}
