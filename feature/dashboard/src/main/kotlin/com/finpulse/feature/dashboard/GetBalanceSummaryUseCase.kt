package com.finpulse.feature.dashboard

import com.finpulse.core.database.FinPulseDatabase
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import javax.inject.Inject

class GetBalanceSummaryUseCase @Inject constructor(private val db: FinPulseDatabase) {
    suspend fun load(): Any? = withContext(Dispatchers.IO) { null }
}
