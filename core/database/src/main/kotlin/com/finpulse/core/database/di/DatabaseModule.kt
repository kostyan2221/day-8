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
