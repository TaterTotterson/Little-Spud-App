package com.tatertotterson.littlespud.android.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.remember
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.lerp
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.material3.Typography

enum class TaterTheme(val id: String, val label: String) {
    TATER("tater", "Tater"),
    LIGHT("tater-light", "Tater Light"),
    BLUEBERRY("blueberry", "Blueberry"),
    MINT("mint", "Mint"),
    GRAPE("grape", "Grape"),
    STRAWBERRY("strawberry", "Strawberry");

    val isLight get() = this == LIGHT

    companion object {
        fun fromId(id: String?) = entries.firstOrNull { it.id == id }
    }
}

private fun rgb(hex: Int) = Color(hex or 0xFF000000.toInt())

private class TaterPalette(
    bg: Int, soft: Int, surface: Int, raised: Int, strong: Int, border: Int, ink: Int, secondaryInk: Int,
    accent: Int, highlight: Int, contrast: Int = 0x211207, positive: Int = 0x4FD18C, negative: Int = 0xFF5C5C,
) {
    val background = rgb(bg)
    val backgroundSoft = rgb(soft)
    val panel = rgb(surface)
    val panelRaised = rgb(raised)
    val panelStrong = rgb(strong)
    val line = rgb(border)
    val text = rgb(ink)
    val muted = rgb(secondaryInk)
    val accent = rgb(accent)
    val highlight = rgb(highlight)
    val onAccent = rgb(contrast)
    val green = rgb(positive)
    val danger = rgb(negative)
}

private val palettes = mapOf(
    TaterTheme.TATER to TaterPalette(0x111213, 0x151617, 0x1A1B1D, 0x202225, 0x26292D, 0x2A2C30, 0xF1EEE8, 0xA8A096, 0xD65A1F, 0xF08345),
    TaterTheme.LIGHT to TaterPalette(0xF5F3EF, 0xEEECE7, 0xFFFFFF, 0xF7F6F3, 0xEEECE7, 0xDDD8D0, 0x292622, 0x6D665D, 0xAE4316, 0xAE4316, 0xFFFFFF, 0x277348, 0xB93445),
    TaterTheme.BLUEBERRY to TaterPalette(0x0B1019, 0x101824, 0x151D29, 0x1B2635, 0x223246, 0x29394E, 0xEDF5FF, 0x9CABBF, 0x4285F4, 0x70B7FF, 0x0B1019),
    TaterTheme.MINT to TaterPalette(0x0A1210, 0x101B18, 0x14201C, 0x182923, 0x20352E, 0x29443A, 0xEDF8F4, 0x97AAA3, 0x32B58D, 0x67D6B1, 0x0A1210),
    TaterTheme.GRAPE to TaterPalette(0x120E19, 0x1A1423, 0x21192C, 0x292036, 0x352944, 0x47385A, 0xF6F0FF, 0xAEA0BD, 0x9B6CF4, 0xC18AFF, 0x120E19),
    TaterTheme.STRAWBERRY to TaterPalette(0x160E13, 0x21151C, 0x281A22, 0x30202A, 0x3E2935, 0x533746, 0xFFF1F6, 0xB8A0AA, 0xE75F91, 0xFF8FB6, 0x160E13),
)
private val LocalPalette = staticCompositionLocalOf { palettes.getValue(TaterTheme.TATER) }
val LocalTaterTheme = staticCompositionLocalOf { TaterTheme.TATER }

val SpudBackground: Color @Composable get() = LocalPalette.current.background
val SpudBackgroundSoft: Color @Composable get() = LocalPalette.current.backgroundSoft
val SpudPanel: Color @Composable get() = LocalPalette.current.panel
val SpudPanelRaised: Color @Composable get() = LocalPalette.current.panelRaised
val SpudPanelStrong: Color @Composable get() = LocalPalette.current.panelStrong
val SpudText: Color @Composable get() = LocalPalette.current.text
val SpudMuted: Color @Composable get() = LocalPalette.current.muted
val SpudOrange: Color @Composable get() = LocalPalette.current.accent
val SpudOrangeLight: Color @Composable get() = LocalPalette.current.highlight
val SpudGreen: Color @Composable get() = LocalPalette.current.green
val SpudDanger: Color @Composable get() = LocalPalette.current.danger
val SpudOnAccent: Color @Composable get() = LocalPalette.current.onAccent

private val LittleSpudShapes = Shapes(
    extraSmall = RoundedCornerShape(8.dp),
    small = RoundedCornerShape(10.dp),
    medium = RoundedCornerShape(14.dp),
    large = RoundedCornerShape(18.dp),
    extraLarge = RoundedCornerShape(24.dp),
)

private val LittleSpudTypography = Typography(
    headlineLarge = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium, fontSize = 30.sp, lineHeight = 36.sp),
    headlineSmall = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium, fontSize = 24.sp, lineHeight = 29.sp),
    titleLarge = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium, fontSize = 20.sp, lineHeight = 25.sp),
    titleMedium = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium, fontSize = 17.sp, lineHeight = 22.sp),
    bodyLarge = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Normal, fontSize = 15.sp, lineHeight = 21.sp),
    bodyMedium = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Normal, fontSize = 14.sp, lineHeight = 20.sp),
    bodySmall = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Normal, fontSize = 11.sp, lineHeight = 16.sp),
    labelLarge = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium, fontSize = 12.sp, lineHeight = 16.sp),
    labelMedium = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Medium, fontSize = 10.sp, lineHeight = 14.sp),
    labelSmall = TextStyle(fontFamily = FontFamily.SansSerif, fontWeight = FontWeight.Normal, fontSize = 9.sp, lineHeight = 12.sp),
)

@Composable
fun LittleSpudTheme(theme: TaterTheme = TaterTheme.TATER, content: @Composable () -> Unit) {
    val palette = palettes.getValue(theme)
    val colors = remember(theme) { taterColorScheme(theme, palette) }
    CompositionLocalProvider(LocalTaterTheme provides theme, LocalPalette provides palette) {
        MaterialTheme(colorScheme = colors, shapes = LittleSpudShapes, typography = LittleSpudTypography, content = content)
    }
}

private fun taterColorScheme(theme: TaterTheme, palette: TaterPalette): androidx.compose.material3.ColorScheme {
    val defaults = if (theme.isLight) lightColorScheme() else darkColorScheme()
    return defaults.copy(
        primary = palette.highlight, onPrimary = palette.onAccent,
        primaryContainer = if (theme == TaterTheme.TATER) rgb(0x3D2419) else lerp(palette.panel, palette.accent, 0.18f),
        onPrimaryContainer = if (theme == TaterTheme.TATER) rgb(0xFFD9C4) else palette.text,
        secondary = palette.highlight, onSecondary = if (theme == TaterTheme.TATER) Color.Black else palette.onAccent,
        secondaryContainer = lerp(palette.panel, palette.accent, 0.12f), onSecondaryContainer = palette.text,
        background = palette.background, onBackground = palette.text,
        surface = palette.panel, onSurface = palette.text, surfaceVariant = palette.panelRaised, onSurfaceVariant = palette.muted,
        surfaceTint = palette.accent,
        surfaceContainer = palette.panelRaised, surfaceContainerLow = palette.panel, surfaceContainerHigh = palette.panelStrong,
        error = palette.danger, onError = if (theme.isLight) Color.White else Color.Black,
        outline = palette.line,
        outlineVariant = if (theme == TaterTheme.TATER) rgb(0x24262A) else palette.line,
    )
}
