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
