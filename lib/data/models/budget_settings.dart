// Purpose: Stores monthly and per-category budget limits for offline use.
class BudgetSettings {
  const BudgetSettings({
    required this.monthlyBudget,
    required this.categoryLimits,
  });

  factory BudgetSettings.empty() {
    return const BudgetSettings(
      monthlyBudget: 0,
      categoryLimits: <String, double>{},
    );
  }

  final double monthlyBudget;
  final Map<String, double> categoryLimits;

  double limitFor(String categoryKey) {
    return categoryLimits[categoryKey] ?? 0;
  }

  BudgetSettings copyWith({
    double? monthlyBudget,
    Map<String, double>? categoryLimits,
  }) {
    return BudgetSettings(
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      categoryLimits:
          categoryLimits ?? Map<String, double>.from(this.categoryLimits),
    );
  }
}
