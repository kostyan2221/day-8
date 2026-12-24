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
