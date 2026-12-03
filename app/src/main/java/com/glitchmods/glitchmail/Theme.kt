package com.glitchmods.glitchmail

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ProvideTextStyle
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily

// Warna disamakan dengan assets/style.css website.
object GM {
    /** Mode gelap aktif (diatur oleh GlitchTheme dari pilihan Tema). */
    var dark by mutableStateOf(false)

    val Bg get() = if (dark) Color(0xFF0B1220) else Color(0xFFF3F6FD)
    val Card get() = if (dark) Color(0xFF131D33) else Color.White
    val Ink get() = if (dark) Color(0xFFF1F5F9) else Color(0xFF0F172A)
    val Ink2 get() = if (dark) Color(0xFFCBD5E1) else Color(0xFF334155)
    val Mute get() = if (dark) Color(0xFF94A3B8) else Color(0xFF8590A6)
    val Line get() = if (dark) Color(0xFF243250) else Color(0xFFE7EBF5)
    val Brand get() = if (dark) Color(0xFF4F8CFF) else Color(0xFF2563EB)
    val Grad = Brush.linearGradient(listOf(Color(0xFF2B7DF2), Color(0xFF2563EB), Color(0xFF4B47DC)))
    val Rose get() = if (dark) Color(0xFFFF5A78) else Color(0xFFDC2644)
    val Green get() = if (dark) Color(0xFF34D399) else Color(0xFF059669)

    // Warna kartu referral (sama dengan .step / .ref-box di style.css website)
    val Soft get() = if (dark) Color(0xFF1A2442) else Color(0xFFF8FAFF)
    val SoftLine get() = if (dark) Color(0xFF243250) else Color(0xFFDBE8FF)
    val StepLine get() = if (dark) Color(0xFF243250) else Color(0xFFE1EAFB)
    val VioSoft get() = if (dark) Color(0xFF241A3D) else Color(0xFFF7F2FF)
    val VioLine get() = if (dark) Color(0xFF3A2A5E) else Color(0xFFE6D9FB)
    val Violet get() = if (dark) Color(0xFFC084FC) else Color(0xFF7C3AED)
    val VioLabel get() = Color(0xFFA78BFA)

    // Pasangan (latar, ikon) tiap warna tile.
    val TileBlue get() = if (dark) Color(0xFF16284A) to Color(0xFF6CA2FF) else Color(0xFFE6F0FF) to Color(0xFF2563EB)
    val TileSky get() = if (dark) Color(0xFF10303F) to Color(0xFF55BDF0) else Color(0xFFE1F2FC) to Color(0xFF0A7BB8)
    val TileAmber get() = if (dark) Color(0xFF3A2A0E) to Color(0xFFFFB84D) else Color(0xFFFFF3E0) to Color(0xFFE08A00)
    val TileViolet get() = if (dark) Color(0xFF2B1C47) to Color(0xFFC084FC) else Color(0xFFF3E8FF) to Color(0xFF9333EA)
    val TileRose get() = if (dark) Color(0xFF3F1620) to Color(0xFFFF6B85) else Color(0xFFFFE6EA) to Color(0xFFDC2644)
    val TileIndigo get() = if (dark) Color(0xFF1E2149) to Color(0xFF8B85FF) else Color(0xFFE9EBFF) to Color(0xFF4F46E5)
    val TileGreen get() = if (dark) Color(0xFF0F3327) to Color(0xFF34D399) else Color(0xFFE0F7EC) to Color(0xFF059669)
    val TileTeal get() = if (dark) Color(0xFF0E3330) to Color(0xFF2DD4BF) else Color(0xFFDCF6F3) to Color(0xFF0D9488)
    val TileSlate get() = if (dark) Color(0xFF1E293B) to Color(0xFF94A3B8) else Color(0xFFEEF1F6) to Color(0xFF64748B)
}

@Composable
fun GlitchTheme(font: FontFamily?, dark: Boolean = false, content: @Composable () -> Unit) {
    GM.dark = dark
    val ff = font ?: FontFamily.Default
    val b = Typography()
    val typo = Typography(
        displayLarge = b.displayLarge.copy(fontFamily = ff), displayMedium = b.displayMedium.copy(fontFamily = ff),
        displaySmall = b.displaySmall.copy(fontFamily = ff), headlineLarge = b.headlineLarge.copy(fontFamily = ff),
        headlineMedium = b.headlineMedium.copy(fontFamily = ff), headlineSmall = b.headlineSmall.copy(fontFamily = ff),
        titleLarge = b.titleLarge.copy(fontFamily = ff), titleMedium = b.titleMedium.copy(fontFamily = ff),
        titleSmall = b.titleSmall.copy(fontFamily = ff), bodyLarge = b.bodyLarge.copy(fontFamily = ff),
        bodyMedium = b.bodyMedium.copy(fontFamily = ff), bodySmall = b.bodySmall.copy(fontFamily = ff),
        labelLarge = b.labelLarge.copy(fontFamily = ff), labelMedium = b.labelMedium.copy(fontFamily = ff),
        labelSmall = b.labelSmall.copy(fontFamily = ff),
    )
    MaterialTheme(
        colorScheme = if (dark) darkColorScheme(
            primary = GM.Brand, background = GM.Bg, surface = GM.Card,
            onSurface = GM.Ink, onBackground = GM.Ink, error = GM.Rose,
        ) else lightColorScheme(
            primary = GM.Brand, background = GM.Bg, surface = GM.Card,
            onSurface = GM.Ink, onBackground = GM.Ink, error = GM.Rose,
        ),
        typography = typo,
    ) {
        ProvideTextStyle(TextStyle(fontFamily = ff)) { content() }
    }
}
