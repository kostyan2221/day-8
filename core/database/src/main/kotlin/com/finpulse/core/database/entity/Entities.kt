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
