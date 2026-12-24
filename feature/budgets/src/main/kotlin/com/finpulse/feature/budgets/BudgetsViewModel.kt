package com.finpulse.feature.budgets

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class BudgetsViewModel @Inject constructor(private val useCase: CheckBudgetLimitUseCase) : ViewModel() {
    private val _state = MutableStateFlow<Any?>(null)
    val state: StateFlow<Any?> = _state.asStateFlow()

    init { viewModelScope.launch { _state.value = useCase.load() } }
}
