package com.finpulse.core.ui

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import java.text.NumberFormat
import java.util.Locale

fun formatMinor(minor: Long, currencyCode: String = "RUB"): String {
    val fmt = NumberFormat.getCurrencyInstance(Locale("ru", "RU"))
    return fmt.format(minor / 100.0).replace("RUB", currencyCode)
}

@Composable
fun NumPadView(onDigit: (Char) -> Unit, onDelete: () -> Unit, onDone: () -> Unit, modifier: Modifier = Modifier) {
    val rows = listOf("123", "456", "789", "0.,", "←")
    Column(modifier, verticalArrangement = Arrangement.spacedBy(8.dp)) {
        rows.forEach { row ->
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                row.forEach { ch ->
                    OutlinedButton(onClick = {
                        when (ch) { '←' -> onDelete(); else -> onDigit(ch) }
                    }, modifier = Modifier.weight(1f)) { Text(ch.toString()) }
                }
            }
        }
        Button(onClick = onDone, modifier = Modifier.fillMaxWidth()) { Text("Готово") }
    }
}

@Composable
fun AmountText(minor: Long, currencyCode: String = "RUB") {
    Text(formatMinor(minor, currencyCode), style = MaterialTheme.typography.headlineSmall)
}

@Composable
fun AmountInput(value: String, onChange: (String) -> Unit, modifier: Modifier = Modifier) {
    OutlinedTextField(
        value = value, onValueChange = onChange, modifier = modifier,
        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
        label = { Text("Сумма") }
    )
}
