// Purpose: Encapsulates local finance persistence so UI stays decoupled from Hive.
library;

import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../models/budget_settings.dart';
import '../models/transaction_model.dart';

class FinanceRepository {
  FinanceRepository({
    required Box<TransactionModel> transactionsBox,
    required Box<BudgetSettings> budgetBox,
  }) : _transactionsBox = transactionsBox,
       _budgetBox = budgetBox;

  final Box<TransactionModel> _transactionsBox;
  final Box<BudgetSettings> _budgetBox;

  List<TransactionModel> getTransactions() {
    final List<TransactionModel> items = _transactionsBox.values.toList(
      growable: false,
    );
    items.sort(
      (TransactionModel left, TransactionModel right) =>
          right.date.compareTo(left.date),
    );
    return items;
  }

  Future<void> saveTransaction(TransactionModel transaction) async {
    await _transactionsBox.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await _transactionsBox.delete(id);
  }

  BudgetSettings getBudgetSettings() {
    return _budgetBox.get(
          AppConstants.budgetSettingsKey,
          defaultValue: BudgetSettings.empty(),
        ) ??
        BudgetSettings.empty();
  }

  Future<void> saveBudgetSettings(BudgetSettings settings) async {
    await _budgetBox.put(AppConstants.budgetSettingsKey, settings);
  }

  Future<void> clearAllData() async {
    await _transactionsBox.clear();
    await _budgetBox.clear();
  }
}
