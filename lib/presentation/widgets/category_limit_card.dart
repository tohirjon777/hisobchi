// Purpose: Visualizes per-category budget usage with a clean progress design.
library;

import 'package:flutter/material.dart';

import '../../data/models/category_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import 'app_card.dart';

class CategoryLimitCard extends StatelessWidget {
  const CategoryLimitCard({
    super.key,
    required this.category,
    required this.spent,
    required this.limit,
    required this.currencyCode,
    required this.onEdit,
  });

  final CategoryModel category;
  final double spent;
  final double limit;
  final String currencyCode;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double ratio = limit <= 0 ? 0 : (spent / limit).clamp(0, 1);
    final bool isWarning = limit > 0 && ratio >= 0.8;
    final bool isExceeded = limit > 0 && spent > limit;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(category.icon, color: category.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            limit > 0
                ? '${CurrencyFormatter.format(spent, currencyCode)} / ${CurrencyFormatter.format(limit, currencyCode)}'
                : 'Limit qo‘yilmagan',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: limit <= 0 ? 0 : ratio,
              minHeight: 10,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                isExceeded
                    ? AppColors.expense
                    : isWarning
                    ? AppColors.warning
                    : category.color,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            limit <= 0
                ? 'Bu kategoriya uchun limit belgilanmagan.'
                : isExceeded
                ? 'Limit oshib ketdi. Xarajatni qisqartirish tavsiya etiladi.'
                : isWarning
                ? 'Limitga yaqinlashdingiz.'
                : 'Xarajat nazorat ostida.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isExceeded
                  ? AppColors.expense
                  : isWarning
                  ? AppColors.warning
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
