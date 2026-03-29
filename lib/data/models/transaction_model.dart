// Purpose: Represents a single income or expense record stored locally.
enum TransactionType { income, expense }

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.amount,
    required this.note,
    required this.date,
    required this.categoryKey,
    required this.type,
  });

  final String id;
  final double amount;
  final String note;
  final DateTime date;
  final String categoryKey;
  final TransactionType type;

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;

  TransactionModel copyWith({
    String? id,
    double? amount,
    String? note,
    DateTime? date,
    String? categoryKey,
    TransactionType? type,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      date: date ?? this.date,
      categoryKey: categoryKey ?? this.categoryKey,
      type: type ?? this.type,
    );
  }
}
