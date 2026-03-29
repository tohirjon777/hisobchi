// Purpose: Displays the main finance overview, category highlights, and recent transactions.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_categories.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/finance_analytics.dart';
import '../animations/app_page_route.dart';
import '../providers/app_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/home_banner_ad.dart';
import '../widgets/summary_balance_card.dart';
import '../widgets/transaction_tile.dart';
import 'add_edit_transaction_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final financeState = ref.watch(financeControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final DateTime now = DateTime.now();
    final double monthIncome = FinanceAnalytics.incomeForMonth(
      financeState.transactions,
      now,
    );
    final double monthExpense = FinanceAnalytics.expenseForMonth(
      financeState.transactions,
      now,
    );
    final double balance = FinanceAnalytics.totalBalance(
      financeState.transactions,
    );
    final double remainingBudget =
        financeState.budgetSettings.monthlyBudget - monthExpense;
    final monthCategories = FinanceAnalytics.sortedCategoryExpenses(
      financeState.transactions,
      FinanceAnalytics.rangeForFilter(StatisticsFilter.monthly, now),
    ).take(4).toList();
    final recentTransactions = FinanceAnalytics.recentTransactions(
      financeState.transactions,
      limit: 5,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: <Widget>[
          Text(
                'Moliyaviy nazorat',
                style: Theme.of(context).textTheme.headlineMedium,
              )
              .animate()
              .fadeIn(duration: 350.ms)
              .slideY(begin: 0.18, end: 0, duration: 350.ms),
          const SizedBox(height: 6),
          Text(
                '${DateFormat('dd MMMM, EEEE', 'uz_UZ').format(now)} • Bugungi ko‘rinish',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
              .animate()
              .fadeIn(delay: 100.ms, duration: 350.ms)
              .slideY(begin: 0.18, end: 0, duration: 350.ms),
          const SizedBox(height: 22),
          SummaryBalanceCard(
                balance: balance,
                monthIncome: monthIncome,
                monthExpense: monthExpense,
                remainingBudget: remainingBudget,
                currencyCode: settings.currencyCode,
              )
              .animate()
              .fadeIn(delay: 180.ms, duration: 400.ms)
              .slideY(begin: 0.2, end: 0, duration: 400.ms),
          const SizedBox(height: 24),
          Text(
                'Kategoriya bo‘yicha shu oy',
                style: Theme.of(context).textTheme.titleMedium,
              )
              .animate()
              .fadeIn(delay: 260.ms, duration: 350.ms)
              .slideY(begin: 0.18, end: 0, duration: 350.ms),
          const SizedBox(height: 14),
          if (monthCategories.isEmpty)
            EmptyStateView(
                  icon: Icons.auto_graph_rounded,
                  title: 'Hali statistika yo‘q',
                  subtitle:
                      'Birinchi xarajatingizni qo‘shing va bu yerda kategoriya bo‘yicha taqsimotni ko‘ring.',
                  buttonLabel: 'Tranzaksiya qo‘shish',
                  onPressed: () {
                    Navigator.of(context).push(
                      AppPageRoute<void>(
                        child: const AddEditTransactionScreen(),
                      ),
                    );
                  },
                )
                .animate()
                .fadeIn(delay: 320.ms, duration: 350.ms)
                .slideY(begin: 0.18, end: 0, duration: 350.ms)
          else
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: monthCategories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (BuildContext context, int index) {
                  final entry = monthCategories[index];
                  final category = AppCategories.byKey(entry.key);
                  return SizedBox(
                    width: 164,
                    child:
                        AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    height: 46,
                                    width: 46,
                                    decoration: BoxDecoration(
                                      color: category.color.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Icon(
                                      category.icon,
                                      color: category.color,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    category.title,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    CurrencyFormatter.format(
                                      entry.value,
                                      settings.currencyCode,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ],
                              ),
                            )
                            .animate()
                            .fadeIn(
                              delay: (280 + (index * 80)).ms,
                              duration: 350.ms,
                            )
                            .slideX(begin: 0.12, end: 0, duration: 350.ms),
                  );
                },
              ),
            ),
          const SizedBox(height: 26),
          Text(
                'Oxirgi tranzaksiyalar',
                style: Theme.of(context).textTheme.titleMedium,
              )
              .animate()
              .fadeIn(delay: 420.ms, duration: 350.ms)
              .slideY(begin: 0.18, end: 0, duration: 350.ms),
          const SizedBox(height: 14),
          if (recentTransactions.isEmpty)
            EmptyStateView(
                  icon: Icons.receipt_long_rounded,
                  title: 'Tranzaksiya topilmadi',
                  subtitle:
                      'Xarajat yoki daromad qo‘shilgach so‘nggi yozuvlar shu yerda chiqadi.',
                  buttonLabel: 'Yangi yozuv',
                  onPressed: () {
                    Navigator.of(context).push(
                      AppPageRoute<void>(
                        child: const AddEditTransactionScreen(),
                      ),
                    );
                  },
                )
                .animate()
                .fadeIn(delay: 500.ms, duration: 350.ms)
                .slideY(begin: 0.18, end: 0, duration: 350.ms)
          else
            ...recentTransactions.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child:
                    TransactionTile(
                          transaction: entry.value,
                          currencyCode: settings.currencyCode,
                          onTap: () {
                            Navigator.of(context).push(
                              AppPageRoute<void>(
                                child: AddEditTransactionScreen(
                                  transaction: entry.value,
                                ),
                              ),
                            );
                          },
                        )
                        .animate()
                        .fadeIn(
                          delay: (500 + (entry.key * 60)).ms,
                          duration: 320.ms,
                        )
                        .slideX(begin: 0.08, end: 0, duration: 320.ms),
              );
            }),
          const SizedBox(height: 18),
          const HomeBannerAd()
              .animate()
              .fadeIn(delay: 680.ms, duration: 360.ms)
              .slideY(begin: 0.16, end: 0, duration: 360.ms),
        ],
      ),
    );
  }
}
