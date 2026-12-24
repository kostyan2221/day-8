package com.finpulse.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.navigation.compose.*
import com.finpulse.core.ui.FinPulseTheme
import com.finpulse.feature.analytics.AnalyticsScreen
import com.finpulse.feature.budgets.BudgetsScreen
import com.finpulse.feature.dashboard.DashboardScreen
import com.finpulse.feature.settings.SettingsScreen
import com.finpulse.feature.transactions.TransactionsListScreen
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            FinPulseTheme {
                val nav = rememberNavController()
                Scaffold(
                    bottomBar = {
                        NavigationBar {
                            val items = listOf("home" to "Главная", "tx" to "Операции",
                                "budgets" to "Бюджеты", "analytics" to "Аналитика")
                            val current by nav.currentBackStackEntryAsState()
                            items.forEach { (route, label) ->
                                NavigationBarItem(
                                    selected = current?.destination?.route == route,
                                    onClick = { nav.navigate(route) { launchSingleTop = true } },
                                    icon = { Text(label.take(1)) },
                                    label = { Text(label) }
                                )
                            }
                        }
                    }
                ) { padding ->
                    NavHost(nav, startDestination = "home",
                        modifier = Modifier.fillMaxSize().padding(padding)) {
                        composable("home") { DashboardScreen() }
                        composable("tx") { TransactionsListScreen() }
                        composable("budgets") { BudgetsScreen() }
                        composable("analytics") { AnalyticsScreen() }
                        composable("settings") { SettingsScreen() }
                    }
                }
            }
        }
    }
}
