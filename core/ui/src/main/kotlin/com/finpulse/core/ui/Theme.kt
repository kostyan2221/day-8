package com.finpulse.core.ui

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val LightColors = lightColorScheme(
    primary = Color(0xFF1E88E5), secondary = Color(0xFF43A047)
)
private val DarkColors = darkColorScheme(
    primary = Color(0xFF90CAF9), secondary = Color(0xFF81C784)
)

@Composable
fun FinPulseTheme(darkTheme: Boolean = isSystemInDarkTheme(), content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = if (darkTheme) DarkColors else LightColors, content = content)
}
