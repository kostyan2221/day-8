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
