import 'package:flutter_test/flutter_test.dart';
import 'package:hisobchi/core/utils/finance_analytics.dart';
import 'package:hisobchi/data/models/transaction_model.dart';

void main() {
  test('total balance subtracts expenses from income', () {
    final List<TransactionModel> transactions = <TransactionModel>[
      TransactionModel(
        id: '1',
        amount: 1000,
        note: 'Salary',
        date: DateTime(2026, 3, 10),
        categoryKey: 'boshqa',
        type: TransactionType.income,
      ),
      TransactionModel(
        id: '2',
        amount: 320,
        note: 'Food',
        date: DateTime(2026, 3, 11),
        categoryKey: 'ovqat',
        type: TransactionType.expense,
      ),
    ];

    expect(FinanceAnalytics.totalBalance(transactions), 680);
  });
}
