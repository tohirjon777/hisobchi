// Purpose: Lets the user define monthly and per-category spending limits.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/finance_analytics.dart';
import '../providers/app_providers.dart';
import '../providers/finance_controller.dart';
import '../widgets/app_card.dart';
import '../widgets/category_limit_card.dart';
import '../widgets/empty_state_view.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final financeState = ref.watch(financeControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final FinanceController controller = ref.read(
      financeControllerProvider.notifier,
    );
    final double monthlyExpense = FinanceAnalytics.expenseForMonth(
      financeState.transactions,
      DateTime.now(),
    );
    final double monthlyBudget = financeState.budgetSettings.monthlyBudget;
    final double ratio = monthlyBudget <= 0
        ? 0
        : (monthlyExpense / monthlyBudget).clamp(0, 1);
    final bool showEmptyState =
        monthlyBudget <= 0 &&
        financeState.budgetSettings.categoryLimits.isEmpty;
    final warningCategories = AppCategories.items.where((category) {
      final double limit = financeState.budgetSettings.limitFor(category.key);
      if (limit <= 0) {
        return false;
      }
      final double spent = FinanceAnalytics.categoryExpenseForMonth(
        financeState.transactions,
        category.key,
        DateTime.now(),
      );
      return spent / limit >= 0.8;
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: <Widget>[
          Text(
            'Budjet',
            style: Theme.of(context).textTheme.headlineMedium,
          ).animate().fadeIn(duration: 320.ms).slideY(begin: 0.14, end: 0),
          const SizedBox(height: 8),
          Text(
                'Oylik limit va kategoriya bo‘yicha xarajat nazorati',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
              .animate()
              .fadeIn(delay: 90.ms, duration: 320.ms)
              .slideY(begin: 0.14, end: 0),
          const SizedBox(height: 18),
          AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Oylik budjet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => _showMonthlyBudgetDialog(
                            context,
                            controller,
                            currentBudget: monthlyBudget,
                          ),
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text('Tahrirlash'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      monthlyBudget > 0
                          ? CurrencyFormatter.format(
                              monthlyBudget,
                              settings.currencyCode,
                            )
                          : 'Budjet belgilanmagan',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Shu oy sarflandi: ${CurrencyFormatter.format(monthlyExpense, settings.currencyCode)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 12,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          ratio >= 1
                              ? AppColors.expense
                              : ratio >= 0.8
                              ? AppColors.warning
                              : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      monthlyBudget <= 0
                          ? 'Budjet qo‘ysangiz, qolgan limit shu yerda ko‘rinadi.'
                          : ratio >= 1
                          ? 'Budjet limiti oshib ketdi.'
                          : ratio >= 0.8
                          ? 'Budjetga yaqinlashdingiz.'
                          : 'Budjet me’yorda.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ratio >= 1
                            ? AppColors.expense
                            : ratio >= 0.8
                            ? AppColors.warning
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
              .animate()
              .fadeIn(delay: 180.ms, duration: 340.ms)
              .slideY(begin: 0.16, end: 0),
          if (showEmptyState) ...<Widget>[
            const SizedBox(height: 18),
            EmptyStateView(
                  icon: Icons.savings_outlined,
                  title: 'Budjet hali sozlanmagan',
                  subtitle:
                      'Oylik yoki kategoriya bo‘yicha limit qo‘ying va xarajatlaringizni faol nazorat qiling.',
                  buttonLabel: 'Budjet qo‘yish',
                  onPressed: () => _showMonthlyBudgetDialog(
                    context,
                    controller,
                    currentBudget: monthlyBudget,
                  ),
                )
                .animate()
                .fadeIn(delay: 260.ms, duration: 340.ms)
                .slideY(begin: 0.16, end: 0),
          ],
          if (warningCategories.isNotEmpty) ...<Widget>[
            const SizedBox(height: 18),
            AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Ogohlantirishlar',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...warningCategories.map((category) {
                        final double limit = financeState.budgetSettings
                            .limitFor(category.key);
                        final double spent =
                            FinanceAnalytics.categoryExpenseForMonth(
                              financeState.transactions,
                              category.key,
                              DateTime.now(),
                            );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            '${category.title}: ${CurrencyFormatter.format(spent, settings.currencyCode)} / ${CurrencyFormatter.format(limit, settings.currencyCode)}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        );
                      }),
                    ],
                  ),
                )
                .animate()
                .fadeIn(delay: 300.ms, duration: 340.ms)
                .slideY(begin: 0.16, end: 0),
          ],
          const SizedBox(height: 18),
          Text(
                'Kategoriya limitlari',
                style: Theme.of(context).textTheme.titleMedium,
              )
              .animate()
              .fadeIn(delay: 340.ms, duration: 320.ms)
              .slideY(begin: 0.14, end: 0),
          const SizedBox(height: 14),
          ...AppCategories.items.asMap().entries.map((entry) {
            final category = entry.value;
            final double limit = financeState.budgetSettings.limitFor(
              category.key,
            );
            final double spent = FinanceAnalytics.categoryExpenseForMonth(
              financeState.transactions,
              category.key,
              DateTime.now(),
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child:
                  CategoryLimitCard(
                        category: category,
                        spent: spent,
                        limit: limit,
                        currencyCode: settings.currencyCode,
                        onEdit: () => _showCategoryLimitDialog(
                          context,
                          controller,
                          categoryTitle: category.title,
                          categoryKey: category.key,
                          currentLimit: limit,
                        ),
                      )
                      .animate()
                      .fadeIn(
                        delay: (380 + (entry.key * 50)).ms,
                        duration: 320.ms,
                      )
                      .slideY(begin: 0.12, end: 0),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _showMonthlyBudgetDialog(
    BuildContext context,
    FinanceController controller, {
    required double currentBudget,
  }) async {
    final TextEditingController textController = TextEditingController(
      text: currentBudget > 0 ? currentBudget.toStringAsFixed(0) : '',
    );

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Oylik budjet'),
          content: TextField(
            controller: textController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Summa',
              hintText: 'Masalan 3000000',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Bekor qilish'),
            ),
            FilledButton(
              onPressed: () async {
                final double value =
                    double.tryParse(textController.text.replaceAll(',', '.')) ??
                    0;
                await controller.setMonthlyBudget(value);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Saqlash'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCategoryLimitDialog(
    BuildContext context,
    FinanceController controller, {
    required String categoryTitle,
    required String categoryKey,
    required double currentLimit,
  }) async {
    final TextEditingController textController = TextEditingController(
      text: currentLimit > 0 ? currentLimit.toStringAsFixed(0) : '',
    );

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('$categoryTitle limiti'),
          content: TextField(
            controller: textController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Limit',
              hintText: 'Masalan 500000',
            ),
          ),
          actions: <Widget>[
            if (currentLimit > 0)
              TextButton(
                onPressed: () async {
                  await controller.setCategoryLimit(categoryKey, 0);
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                },
                child: const Text('O‘chirish'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Bekor qilish'),
            ),
            FilledButton(
              onPressed: () async {
                final double value =
                    double.tryParse(textController.text.replaceAll(',', '.')) ??
                    0;
                await controller.setCategoryLimit(categoryKey, value);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Saqlash'),
            ),
          ],
        );
      },
    );
  }
}
