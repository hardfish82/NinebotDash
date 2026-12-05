// Copyright (c) 2026 Fancy (zyfzsi) <https://github.com/zyfzsi/NinebotDash>
// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).

package com.zyfzsi.ninebotdash.ui

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.ExperimentalTextApi
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontVariation
import androidx.compose.ui.text.font.FontWeight
import com.zyfzsi.ninebotdash.R

/**
 * NinebotDash design tokens.
 *
 * Calm, low-glare dark palette tuned for glanceable use on a handlebar mount:
 * neutral graphite surfaces, one brand accent (cyan) and semantic status colors.
 */
object DashColors {
    // Surfaces
    val BgObsidian = Color(0xFF0B0E14)
    val CardSurface = Color(0xFF151A23)
    val CardSurfaceHigh = Color(0xFF1D2330)
    val CardBorder = Color(0x14FFFFFF)
    val Separator = Color(0x12FFFFFF)

    // Brand & semantic
    val Cyan = Color(0xFF22D3EE)
    val CyanMuted = Color(0x2622D3EE)
    val Blue = Color(0xFF60A5FA)
    val Green = Color(0xFF34D399)
    val Amber = Color(0xFFFBBF24)
    val Red = Color(0xFFEF4444)
    val Purple = Color(0xFFA78BFA)

    // Text
    val TextPrimary = Color(0xFFF1F5F9)
    val TextSecondary = Color(0xFF94A3B8)
    val TextTertiary = Color(0xFF64748B)

    /** Foreground used on top of a filled [Cyan] surface. */
    val OnCyan = Color(0xFF04141A)
}

private val DarkScheme = darkColorScheme(
    primary = DashColors.Cyan,
    onPrimary = DashColors.OnCyan,
    primaryContainer = DashColors.CyanMuted,
    onPrimaryContainer = DashColors.Cyan,
    secondary = DashColors.Blue,
    background = DashColors.BgObsidian,
    surface = DashColors.CardSurface,
    surfaceVariant = DashColors.CardSurfaceHigh,
    surfaceContainer = DashColors.CardSurface,
    surfaceContainerHigh = DashColors.CardSurfaceHigh,
    surfaceContainerLow = DashColors.BgObsidian,
    onBackground = DashColors.TextPrimary,
    onSurface = DashColors.TextPrimary,
    onSurfaceVariant = DashColors.TextSecondary,
    outline = Color(0x33FFFFFF),
    outlineVariant = DashColors.CardBorder,
    error = DashColors.Red
)

@OptIn(ExperimentalTextApi::class)
private val DashFontFamily = FontFamily(
    listOf(FontWeight.Normal, FontWeight.Medium, FontWeight.SemiBold, FontWeight.Bold,
        FontWeight.ExtraBold, FontWeight.Black).map { weight ->
        Font(R.font.noto_sans_sc, weight = weight,
            variationSettings = FontVariation.Settings(FontVariation.weight(weight.weight)))
    }
)

private val DashTypography = Typography().let { defaults ->
    Typography(
        displayLarge = defaults.displayLarge.copy(fontFamily = DashFontFamily),
        displayMedium = defaults.displayMedium.copy(fontFamily = DashFontFamily),
        displaySmall = defaults.displaySmall.copy(fontFamily = DashFontFamily),
        headlineLarge = defaults.headlineLarge.copy(fontFamily = DashFontFamily),
        headlineMedium = defaults.headlineMedium.copy(fontFamily = DashFontFamily),
        headlineSmall = defaults.headlineSmall.copy(fontFamily = DashFontFamily),
        titleLarge = defaults.titleLarge.copy(fontFamily = DashFontFamily),
        titleMedium = defaults.titleMedium.copy(fontFamily = DashFontFamily),
        titleSmall = defaults.titleSmall.copy(fontFamily = DashFontFamily),
        bodyLarge = defaults.bodyLarge.copy(fontFamily = DashFontFamily),
        bodyMedium = defaults.bodyMedium.copy(fontFamily = DashFontFamily),
        bodySmall = defaults.bodySmall.copy(fontFamily = DashFontFamily),
        labelLarge = defaults.labelLarge.copy(fontFamily = DashFontFamily),
        labelMedium = defaults.labelMedium.copy(fontFamily = DashFontFamily),
        labelSmall = defaults.labelSmall.copy(fontFamily = DashFontFamily)
    )
}

@Composable
fun NinebotDashTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = DarkScheme,
        typography = DashTypography,
        content = content
    )
}
