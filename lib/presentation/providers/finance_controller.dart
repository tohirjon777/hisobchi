// Purpose: Owns finance state mutations and keeps repository access out of the UI layer.
import 'package:flutter_riverpod/legacy.dart';

import '../../data/models/budget_settings.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/finance_repository.dart';

class FinanceState {
  const FinanceState({
    required this.transactions,
    required this.budgetSettings,
  });

  factory FinanceState.fromRepository(FinanceRepository repository) {
    return FinanceState(
      transactions: repository.getTransactions(),
      budgetSettings: repository.getBudgetSettings(),
    );
  }

  final List<TransactionModel> transactions;
  final BudgetSettings budgetSettings;

  FinanceState copyWith({
    List<TransactionModel>? transactions,
    BudgetSettings? budgetSettings,
  }) {
    return FinanceState(
      transactions: transactions ?? this.transactions,
      budgetSettings: budgetSettings ?? this.budgetSettings,
    );
  }
}

class FinanceController extends StateNotifier<FinanceState> {
  FinanceController(this._repository)
    : super(FinanceState.fromRepository(_repository));

  final FinanceRepository _repository;

  Future<void> refresh() async {
    state = FinanceState.fromRepository(_repository);
  }

  Future<void> saveTransaction(TransactionModel transaction) async {
    await _repository.saveTransaction(transaction);
    await refresh();
  }

  Future<void> deleteTransaction(String id) async {
    await _repository.deleteTransaction(id);
    await refresh();
  }

  Future<void> setMonthlyBudget(double amount) async {
    final BudgetSettings settings = state.budgetSettings.copyWith(
      monthlyBudget: amount,
    );
    await _repository.saveBudgetSettings(settings);
    state = state.copyWith(budgetSettings: settings);
  }

  Future<void> setCategoryLimit(String categoryKey, double limit) async {
    final Map<String, double> updatedLimits = Map<String, double>.from(
      state.budgetSettings.categoryLimits,
    );
    if (limit <= 0) {
      updatedLimits.remove(categoryKey);
    } else {
      updatedLimits[categoryKey] = limit;
    }

    final BudgetSettings settings = state.budgetSettings.copyWith(
      categoryLimits: updatedLimits,
    );
    await _repository.saveBudgetSettings(settings);
    state = state.copyWith(budgetSettings: settings);
  }

  Future<void> clearAllData() async {
    await _repository.clearAllData();
    state = FinanceState.fromRepository(_repository);
  }
}
