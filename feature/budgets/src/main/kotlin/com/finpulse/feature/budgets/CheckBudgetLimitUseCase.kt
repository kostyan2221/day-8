package com.finpulse.feature.budgets

import com.finpulse.core.database.FinPulseDatabase
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import javax.inject.Inject

class CheckBudgetLimitUseCase @Inject constructor(private val db: FinPulseDatabase) {
    suspend fun load(): Any? = withContext(Dispatchers.IO) { null }
}
