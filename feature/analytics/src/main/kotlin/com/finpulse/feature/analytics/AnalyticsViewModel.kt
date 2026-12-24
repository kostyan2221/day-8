package com.finpulse.feature.analytics

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class AnalyticsViewModel @Inject constructor(private val useCase: CalculateStatsUseCase) : ViewModel() {
    private val _state = MutableStateFlow<Any?>(null)
    val state: StateFlow<Any?> = _state.asStateFlow()

    init { viewModelScope.launch { _state.value = useCase.load() } }
}
