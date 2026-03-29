// Purpose: Shows the dashboard's main balance and monthly summary metrics.
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import 'app_card.dart';

class SummaryBalanceCard extends StatelessWidget {
  const SummaryBalanceCard({
    super.key,
    required this.balance,
    required this.monthIncome,
    required this.monthExpense,
    required this.remainingBudget,
    required this.currencyCode,
  });

  final double balance;
  final double monthIncome;
  final double monthExpense;
  final double remainingBudget;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AppCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[theme.colorScheme.primary, theme.colorScheme.secondary],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Umumiy balans',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Text(
            CurrencyFormatter.format(balance, currencyCode),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: <Widget>[
              Expanded(
                child: _MetricColumn(
                  label: 'Daromad',
                  value: CurrencyFormatter.format(monthIncome, currencyCode),
                  color: Colors.white,
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Xarajat',
                  value: CurrencyFormatter.format(monthExpense, currencyCode),
                  color: Colors.white,
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Budjet',
                  value: CurrencyFormatter.format(
                    remainingBudget,
                    currencyCode,
                  ),
                  color: remainingBudget >= 0
                      ? Colors.white
                      : AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
