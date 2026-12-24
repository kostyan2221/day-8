#!/usr/bin/env bash
set -euo pipefail
ROOT="${1:-.}"
mkdir -p "$ROOT"; cd "$ROOT"
w() { local p="$1"; mkdir -p "$(dirname "$p")"; cat > "$p"; }

w gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx3g -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
org.gradle.caching=true
org.gradle.parallel=true
EOF

w settings.gradle.kts <<'EOF'
pluginManagement {
    includeBuild("build-logic")
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral() }
}
rootProject.name = "FinPulse"
include(":app")
include(":core:model", ":core:database", ":core:network", ":core:ui")
include(":feature:dashboard", ":feature:transactions", ":feature:budgets",
        ":feature:analytics", ":feature:settings")
EOF

w build.gradle.kts <<'EOF'
plugins {
    alias(libs.plugins.android.application) apply false
    alias(libs.plugins.android.library) apply false
    alias(libs.plugins.kotlin.android) apply false
    alias(libs.plugins.kotlin.compose) apply false
    alias(libs.plugins.kotlin.serialization) apply false
    alias(libs.plugins.ksp) apply false
    alias(libs.plugins.hilt) apply false
}
EOF

w gradle/libs.versions.toml <<'EOF'
[versions]
agp = "8.5.2"
kotlin = "2.0.20"
ksp = "2.0.20-1.0.25"
hilt = "2.51.1"
composeBom = "2024.06.00"
activityCompose = "1.9.0"
navigationCompose = "2.8.0"
room = "2.6.1"
datastore = "1.1.1"
coroutines = "1.8.1"
retrofit = "2.11.0"
okhttp = "4.12.0"
serialization = "1.7.1"
workManager = "2.9.1"
biometric = "1.2.0"
paging = "3.3.0"
lifecycle = "2.8.4"

[libraries]
compose-bom = { module = "androidx.compose:compose-bom", version.ref = "composeBom" }
compose-ui = { module = "androidx.compose.ui:ui" }
compose-material3 = { module = "androidx.compose.material3:material3" }
compose-activity = { module = "androidx.activity:activity-compose", version.ref = "activityCompose" }
navigation-compose = { module = "androidx.navigation:navigation-compose", version.ref = "navigationCompose" }
lifecycle-viewmodel-compose = { module = "androidx.lifecycle:lifecycle-viewmodel-compose", version.ref = "lifecycle" }
lifecycle-runtime-compose = { module = "androidx.lifecycle:lifecycle-runtime-compose", version.ref = "lifecycle" }
hilt-android = { module = "com.google.dagger:hilt-android", version.ref = "hilt" }
hilt-compiler = { module = "com.google.dagger:hilt-compiler", version.ref = "hilt" }
hilt-navigation-compose = { module = "androidx.hilt:hilt-navigation-compose", version = "1.2.0" }
hilt-work = { module = "androidx.hilt:hilt-work", version = "1.2.0" }
room-runtime = { module = "androidx.room:room-runtime", version.ref = "room" }
room-ktx = { module = "androidx.room:room-ktx", version.ref = "room" }
room-compiler = { module = "androidx.room:room-compiler", version.ref = "room" }
room-paging = { module = "androidx.room:room-paging", version.ref = "room" }
datastore-preferences = { module = "androidx.datastore:datastore-preferences", version.ref = "datastore" }
coroutines-android = { module = "org.jetbrains.kotlinx:kotlinx-coroutines-android", version.ref = "coroutines" }
retrofit = { module = "com.squareup.retrofit2:retrofit", version.ref = "retrofit" }
okhttp = { module = "com.squareup.okhttp3:okhttp", version.ref = "okhttp" }
okhttp-logging = { module = "com.squareup.okhttp3:logging-interceptor", version.ref = "okhttp" }
serialization-json = { module = "org.jetbrains.kotlinx:kotlinx-serialization-json", version.ref = "serialization" }
work-runtime = { module = "androidx.work:work-runtime-ktx", version.ref = "workManager" }
biometric = { module = "androidx.biometric:biometric", version.ref = "biometric" }
paging-compose = { module = "androidx.paging:paging-compose", version.ref = "paging" }

[plugins]
android-application = { id = "com.android.application", version.ref = "agp" }
android-library = { id = "com.android.library", version.ref = "agp" }
kotlin-android = { id = "org.jetbrains.kotlin.android", version.ref = "kotlin" }
kotlin-compose = { id = "org.jetbrains.kotlin.plugin.compose", version.ref = "kotlin" }
kotlin-serialization = { id = "org.jetbrains.kotlin.plugin.serialization", version.ref = "kotlin" }
ksp = { id = "com.google.devtools.ksp", version.ref = "ksp" }
hilt = { id = "com.google.dagger.hilt.android", version.ref = "hilt" }
EOF

w build-logic/settings.gradle.kts <<'EOF'
dependencyResolutionManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
rootProject.name = "build-logic"
include(":convention")
EOF

w build-logic/build.gradle.kts <<'EOF'
plugins { `kotlin-dsl` }
dependencies {
    implementation("com.android.tools.build:gradle:8.5.2")
    implementation("org.jetbrains.kotlin:kotlin-gradle-plugin:2.0.20")
    implementation("com.google.devtools.ksp:com.google.devtools.ksp.gradle.plugin:2.0.20-1.0.25")
    implementation("com.google.dagger:hilt-android-gradle-plugin:2.51.1")
}
EOF

w build-logic/convention/build.gradle.kts <<'EOF'
plugins { `kotlin-dsl` }
gradlePlugin {
    plugins {
        register("finpulseApp")     { id = "finpulse.app";     implementationClass = "FinPulseAppConventionPlugin" }
        register("finpulseLibrary") { id = "finpulse.library"; implementationClass = "FinPulseLibraryConventionPlugin" }
        register("finpulseFeature") { id = "finpulse.feature"; implementationClass = "FinPulseFeatureConventionPlugin" }
    }
}
EOF

w build-logic/convention/src/main/kotlin/FinPulseConventionPlugins.kt <<'EOF'
import com.android.build.api.dsl.ApplicationExtension
import com.android.build.api.dsl.LibraryExtension
import org.gradle.api.Plugin
import org.gradle.api.Project
import org.gradle.kotlin.dsl.*

private fun Project.configureAndroidCommon(ext: com.android.build.api.dsl.CommonExtension<*, *, *, *, *, *>) {
    ext.compileSdk = 34
    ext.defaultConfig.minSdk = 26
    ext.compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    extensions.findByType(org.jetbrains.kotlin.gradle.dsl.KotlinJvmProjectExtension::class.java)?.apply {
        compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

class FinPulseAppConventionPlugin : Plugin<Project> {
    override fun apply(target: Project) = with(target) {
        pluginManager.apply("com.android.application")
        pluginManager.apply("org.jetbrains.kotlin.android")
        pluginManager.apply("org.jetbrains.kotlin.plugin.compose")
        extensions.configure<ApplicationExtension> {
            configureAndroidCommon(this)
            buildFeatures.compose = true
        }
    }
}

class FinPulseLibraryConventionPlugin : Plugin<Project> {
    override fun apply(target: Project) = with(target) {
        pluginManager.apply("com.android.library")
        pluginManager.apply("org.jetbrains.kotlin.android")
        extensions.configure<LibraryExtension> { configureAndroidCommon(this) }
    }
}

class FinPulseFeatureConventionPlugin : Plugin<Project> {
    override fun apply(target: Project) = with(target) {
        pluginManager.apply("com.android.library")
        pluginManager.apply("org.jetbrains.kotlin.android")
        pluginManager.apply("org.jetbrains.kotlin.plugin.compose")
        extensions.configure<LibraryExtension> {
            configureAndroidCommon(this)
            buildFeatures.compose = true
        }
    }
}
EOF

w core/model/build.gradle.kts <<'EOF'
plugins { id("finpulse.library") }
dependencies { implementation(libs.coroutines.android) }
EOF
w core/model/src/main/AndroidManifest.xml <<'EOF'
<manifest package="com.finpulse.core.model"/>
EOF
w core/model/src/main/kotlin/com/finpulse/core/model/Models.kt <<'EOF'
package com.finpulse.core.model

enum class TransactionType { INCOME, EXPENSE, TRANSFER }
enum class SyncStatus { SYNCED, PENDING, DELETED }
enum class CategoryType { INCOME, EXPENSE }
enum class Currency(val code: String, val symbol: String) {
    RUB("RUB", "₽"), USD("USD", "$"), EUR("EUR", "€")
}

data class Account(
    val id: Long, val name: String, val balanceMinor: Long,
    val currency: Currency, val colorHex: Long,
    val syncStatus: SyncStatus = SyncStatus.PENDING
)
data class Category(
    val id: Long, val title: String, val type: CategoryType,
    val iconName: String, val colorHex: Long
)
data class Transaction(
    val id: Long, val accountId: Long, val categoryId: Long?,
    val amountMinor: Long, val type: TransactionType,
    val timestamp: Long, val note: String? = null,
    val syncStatus: SyncStatus = SyncStatus.PENDING
)
data class Budget(
    val id: Long, val categoryId: Long, val limitAmountMinor: Long,
    val periodMonth: String, val notifyAtPercent: Int = 80
)
data class BalanceSummary(
    val totalMinor: Long, val currency: Currency,
    val monthExpenseMinor: Long, val monthIncomeMinor: Long
)
data class CategoryStat(
    val categoryId: Long, val title: String, val colorHex: Long,
    val amountMinor: Long, val percent: Float
)
EOF

w core/database/build.gradle.kts <<'EOF'
plugins {
    id("finpulse.library")
    alias(libs.plugins.ksp)
    alias(libs.plugins.hilt)
}
dependencies {
    implementation(project(":core:model"))
    implementation(libs.room.runtime)
    implementation(libs.room.ktx)
    implementation(libs.room.paging)
    ksp(libs.room.compiler)
    implementation(libs.hilt.android)
    ksp(libs.hilt.compiler)
    implementation(libs.coroutines.android)
}
EOF
w core/database/src/main/AndroidManifest.xml <<'EOF'
<manifest package="com.finpulse.core.database"/>
EOF
w core/database/src/main/kotlin/com/finpulse/core/database/entity/Entities.kt <<'EOF'
package com.finpulse.core.database.entity

import androidx.room.Entity
import androidx.room.Index
import androidx.room.PrimaryKey

@Entity(tableName = "accounts")
data class AccountEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val name: String, val balanceMinor: Long, val currency: String,
    val colorHex: Long, val syncStatus: String = "PENDING"
)
@Entity(tableName = "categories")
data class CategoryEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val title: String, val type: String, val iconName: String, val colorHex: Long
)
@Entity(tableName = "transactions",
    indices = [Index("accountId"), Index("categoryId"), Index("timestamp")])
data class TransactionEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val accountId: Long, val categoryId: Long?, val amountMinor: Long,
    val type: String, val timestamp: Long, val note: String? = null,
    val syncStatus: String = "PENDING"
)
@Entity(tableName = "budgets",
    indices = [Index(value = ["categoryId", "periodMonth"], unique = true)])
data class BudgetEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val categoryId: Long, val limitAmountMinor: Long,
    val periodMonth: String, val notifyAtPercent: Int = 80
)
EOF
w core/database/src/main/kotlin/com/finpulse/core/database/dao/Daos.kt <<'EOF'
package com.finpulse.core.database.dao

import androidx.paging.PagingSource
import androidx.room.*
import com.finpulse.core.database.entity.*
import kotlinx.coroutines.flow.Flow

@Dao
interface AccountDao {
    @Query("SELECT * FROM accounts ORDER BY id")
    fun observeAll(): Flow<List<AccountEntity>>
    @Query("SELECT * FROM accounts WHERE id = :id")
    suspend fun getById(id: Long): AccountEntity?
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(a: AccountEntity): Long
    @Query("UPDATE accounts SET balanceMinor = balanceMinor + :delta WHERE id = :id")
    suspend fun adjustBalance(id: Long, delta: Long)
    @Query("SELECT * FROM accounts WHERE syncStatus != 'SYNCED'")
    suspend fun getPending(): List<AccountEntity>
}

@Dao
interface CategoryDao {
    @Query("SELECT * FROM categories ORDER BY title")
    fun observeAll(): Flow<List<CategoryEntity>>
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertAll(c: List<CategoryEntity>)
}

data class CategoryAggregate(val categoryId: Long?, val amountMinor: Long)

@Dao
interface TransactionDao {
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insert(t: TransactionEntity): Long
    @Update suspend fun update(t: TransactionEntity)
    @Query("UPDATE transactions SET syncStatus='DELETED' WHERE id=:id")
    suspend fun markDeleted(id: Long)
    @Query("SELECT * FROM transactions ORDER BY timestamp DESC")
    fun observeAll(): Flow<List<TransactionEntity>>
    @Query("SELECT * FROM transactions ORDER BY timestamp DESC LIMIT :limit")
    fun observeLatest(limit: Int): Flow<List<TransactionEntity>>
    @Query("SELECT * FROM transactions ORDER BY timestamp DESC")
    fun pagingSource(): PagingSource<Int, TransactionEntity>
    @Query("SELECT COALESCE(SUM(amountMinor),0) FROM transactions WHERE type='EXPENSE' AND categoryId=:cid AND timestamp BETWEEN :from AND :to")
    suspend fun sumExpenseByCategory(cid: Long, from: Long, to: Long): Long
    @Query("SELECT COALESCE(SUM(amountMinor),0) FROM transactions WHERE type=:type AND timestamp BETWEEN :from AND :to")
    fun observeSumByType(type: String, from: Long, to: Long): Flow<Long>
    @Query("SELECT categoryId, SUM(amountMinor) AS amountMinor FROM transactions WHERE type='EXPENSE' AND timestamp BETWEEN :from AND :to GROUP BY categoryId ORDER BY amountMinor DESC")
    suspend fun aggregateExpenseByCategory(from: Long, to: Long): List<CategoryAggregate>
    @Query("SELECT * FROM transactions WHERE syncStatus != 'SYNCED'")
    suspend fun getPending(): List<TransactionEntity>
    @Query("UPDATE transactions SET syncStatus='SYNCED' WHERE id IN (:ids)")
    suspend fun markSynced(ids: List<Long>)
}

@Dao
interface BudgetDao {
    @Query("SELECT * FROM budgets WHERE periodMonth=:month")
    fun observeByMonth(month: String): Flow<List<BudgetEntity>>
    @Query("SELECT * FROM budgets WHERE categoryId=:cid AND periodMonth=:month LIMIT 1")
    suspend fun find(cid: Long, month: String): BudgetEntity?
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(b: BudgetEntity): Long
    @Query("DELETE FROM budgets WHERE id=:id")
    suspend fun delete(id: Long)
}
EOF
w core/database/src/main/kotlin/com/finpulse/core/database/FinPulseDatabase.kt <<'EOF'
package com.finpulse.core.database

import androidx.room.Database
import androidx.room.RoomDatabase
import com.finpulse.core.database.dao.*
import com.finpulse.core.database.entity.*

@Database(
    entities = [AccountEntity::class, CategoryEntity::class, TransactionEntity::class, BudgetEntity::class],
    version = 1, exportSchema = false
)
abstract class FinPulseDatabase : RoomDatabase() {
    abstract fun accountDao(): AccountDao
    abstract fun categoryDao(): CategoryDao
    abstract fun transactionDao(): TransactionDao
    abstract fun budgetDao(): BudgetDao
}
EOF
w core/database/src/main/kotlin/com/finpulse/core/database/di/DatabaseModule.kt <<'EOF'
package com.finpulse.core.database.di

import android.content.Context
import androidx.room.Room
import com.finpulse.core.database.FinPulseDatabase
import com.finpulse.core.database.dao.*
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {
    @Provides @Singleton
    fun db(@ApplicationContext c: Context): FinPulseDatabase =
        Room.databaseBuilder(c, FinPulseDatabase::class.java, "finpulse.db")
            .fallbackToDestructiveMigration().build()
    @Provides fun accountDao(db: FinPulseDatabase) = db.accountDao()
    @Provides fun categoryDao(db: FinPulseDatabase) = db.categoryDao()
    @Provides fun transactionDao(db: FinPulseDatabase) = db.transactionDao()
    @Provides fun budgetDao(db: FinPulseDatabase) = db.budgetDao()
}
EOF

w core/network/build.gradle.kts <<'EOF'
plugins {
    id("finpulse.library")
    alias(libs.plugins.kotlin.serialization)
    alias(libs.plugins.hilt)
}
dependencies {
    implementation(project(":core:model"))
    implementation(libs.retrofit)
    implementation(libs.okhttp)
    implementation(libs.okhttp.logging)
    implementation(libs.serialization.json)
    implementation(libs.hilt.android)
    ksp(libs.hilt.compiler)
    implementation(libs.coroutines.android)
}
EOF
w core/network/src/main/AndroidManifest.xml <<'EOF'
<manifest package="com.finpulse.core.network"/>
EOF
w core/network/src/main/kotlin/com/finpulse/core/network/Network.kt <<'EOF'
package com.finpulse.core.network

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.serialization.Serializable

@Serializable data class SyncPayload(val deviceId: String, val transactions: List<SyncItem>)
@Serializable data class SyncItem(
    val id: Long, val accountId: Long, val categoryId: Long?,
    val amountMinor: Long, val type: String, val timestamp: Long,
    val note: String?, val syncStatus: String
)

interface SyncApiService {
    suspend fun push(payload: SyncPayload): Boolean
}

class NetworkMonitor(context: Context) {
    private val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
    private val _online = MutableStateFlow(isCurrentlyOnline())
    val online: StateFlow<Boolean> = _online

    init {
        cm.registerDefaultNetworkCallback(object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) { _online.value = true }
            override fun onLost(network: Network) { _online.value = isCurrentlyOnline() }
        })
    }
    private fun isCurrentlyOnline(): Boolean {
        val caps = cm.getNetworkCapabilities(cm.activeNetwork) ?: return false
        return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }
}
EOF

w core/ui/build.gradle.kts <<'EOF'
plugins {
    id("finpulse.feature")
    alias(libs.plugins.hilt)
}
dependencies {
    implementation(project(":core:model"))
    implementation(platform(libs.compose.bom))
    implementation(libs.compose.ui)
    implementation(libs.compose.material3)
    implementation(libs.hilt.android)
    ksp(libs.hilt.compiler)
}
EOF
w core/ui/src/main/AndroidManifest.xml <<'EOF'
<manifest package="com.finpulse.core.ui"/>
EOF
w core/ui/src/main/kotlin/com/finpulse/core/ui/Theme.kt <<'EOF'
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
EOF
w core/ui/src/main/kotlin/com/finpulse/core/ui/Components.kt <<'EOF'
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
EOF

make_feature() {
  local name="$1" screen="$2" vm="$3" uc="$4"
  local dir="feature/$name"
  local kdir="$dir/src/main/kotlin/com/finpulse/feature/$name"

  w "$dir/build.gradle.kts" <<EOF
plugins {
    id("finpulse.feature")
    alias(libs.plugins.hilt)
}
dependencies {
    implementation(project(":core:model"))
    implementation(project(":core:database"))
    implementation(project(":core:ui"))
    implementation(platform(libs.compose.bom))
    implementation(libs.compose.ui)
    implementation(libs.compose.material3)
    implementation(libs.navigation.compose)
    implementation(libs.lifecycle.viewmodel.compose)
    implementation(libs.hilt.android)
    implementation(libs.hilt.navigation.compose)
    ksp(libs.hilt.compiler)
    implementation(libs.coroutines.android)
}
EOF
  w "$dir/src/main/AndroidManifest.xml" <<EOF
<manifest package="com.finpulse.feature.$name"/>
EOF
  w "$kdir/${screen}Screen.kt" <<EOF
package com.finpulse.feature.$name

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel

@Composable
fun ${screen}Screen(viewModel: ${vm} = hiltViewModel()) {
    val state by viewModel.state.collectAsState()
    Column(Modifier.fillMaxSize().padding(16.dp)) {
        Text("${screen}", style = MaterialTheme.typography.headlineMedium)
        Spacer(Modifier.height(12.dp))
        Text(state.toString())
    }
}
EOF
  w "$kdir/${vm}.kt" <<EOF
package com.finpulse.feature.$name

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class ${vm} @Inject constructor(private val useCase: ${uc}) : ViewModel() {
    private val _state = MutableStateFlow<Any?>(null)
    val state: StateFlow<Any?> = _state.asStateFlow()

    init { viewModelScope.launch { _state.value = useCase.load() } }
}
EOF
  w "$kdir/${uc}.kt" <<EOF
package com.finpulse.feature.$name

import com.finpulse.core.database.FinPulseDatabase
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import javax.inject.Inject

class ${uc} @Inject constructor(private val db: FinPulseDatabase) {
    suspend fun load(): Any? = withContext(Dispatchers.IO) { null }
}
EOF
}

make_feature dashboard    Dashboard    DashboardViewModel    GetBalanceSummaryUseCase
make_feature transactions TransactionsList TransactionsViewModel CreateTransactionUseCase
make_feature budgets      Budgets      BudgetsViewModel      CheckBudgetLimitUseCase
make_feature analytics    Analytics    AnalyticsViewModel    CalculateStatsUseCase
make_feature settings     Settings     SettingsViewModel     ExportCsvUseCase

w app/build.gradle.kts <<'EOF'
plugins {
    id("finpulse.app")
    alias(libs.plugins.hilt)
}
dependencies {
    implementation(project(":core:model"))
    implementation(project(":core:database"))
    implementation(project(":core:network"))
    implementation(project(":core:ui"))
    implementation(project(":feature:dashboard"))
    implementation(project(":feature:transactions"))
    implementation(project(":feature:budgets"))
    implementation(project(":feature:analytics"))
    implementation(project(":feature:settings"))
    implementation(platform(libs.compose.bom))
    implementation(libs.compose.ui)
    implementation(libs.compose.material3)
    implementation(libs.compose.activity)
    implementation(libs.navigation.compose)
    implementation(libs.lifecycle.viewmodel.compose)
    implementation(libs.hilt.android)
    implementation(libs.hilt.navigation.compose)
    ksp(libs.hilt.compiler)
    implementation(libs.work.runtime)
    implementation(libs.biometric)
    implementation(libs.paging.compose)
    implementation(libs.coroutines.android)
}
EOF
w app/src/main/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.finpulse.app">
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.USE_BIOMETRIC"/>
    <application
        android:name=".FinPulseApp"
        android:label="FinPulse"
        android:theme="@android:style/Theme.Material.Light.NoActionBar">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF
w app/src/main/java/com/finpulse/app/FinPulseApp.kt <<'EOF'
package com.finpulse.app

import android.app.Application
import dagger.hilt.android.HiltAndroidApp

@HiltAndroidApp
class FinPulseApp : Application()
EOF
w app/src/main/java/com/finpulse/app/MainActivity.kt <<'EOF'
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
EOF
echo "✅ FinPulse создан"
