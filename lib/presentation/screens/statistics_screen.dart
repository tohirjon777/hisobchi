// Purpose: Shows pie and bar chart insights for weekly, monthly, and yearly expenses.
library;

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_categories.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/finance_analytics.dart';
import '../providers/app_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state_view.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  StatisticsFilter _selectedFilter = StatisticsFilter.monthly;

  @override
  Widget build(BuildContext context) {
    final financeState = ref.watch(financeControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final DateTimeRange range = FinanceAnalytics.rangeForFilter(
      _selectedFilter,
    );
    final pieEntries = FinanceAnalytics.sortedCategoryExpenses(
      financeState.transactions,
      range,
    );
    final double totalExpense = pieEntries.fold<double>(
      0,
      (double total, entry) => total + entry.value,
    );
    final List<ChartBucket> buckets = FinanceAnalytics.chartBuckets(
      financeState.transactions,
      _selectedFilter,
    );
    final TrendAnalysis trend = FinanceAnalytics.buildTrendAnalysis(
      financeState.transactions,
      _selectedFilter,
    );
    final String topCategory = FinanceAnalytics.topCategoryLabel(
      financeState.transactions,
      range,
    );
    final double maxY = buckets.isEmpty
        ? 1
        : math.max(
            buckets
                .map((ChartBucket bucket) => bucket.amount)
                .fold<double>(0, math.max),
            1,
          );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: <Widget>[
          Text(
            'Statistika',
            style: Theme.of(context).textTheme.headlineMedium,
          ).animate().fadeIn(duration: 320.ms).slideY(begin: 0.14, end: 0),
          const SizedBox(height: 8),
          Text(
                'Xarajat trendi va kategoriya tahlili',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
              .animate()
              .fadeIn(delay: 90.ms, duration: 320.ms)
              .slideY(begin: 0.14, end: 0),
          const SizedBox(height: 18),
          SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<StatisticsFilter>(
                  segments: StatisticsFilter.values
                      .map(
                        (StatisticsFilter filter) =>
                            ButtonSegment<StatisticsFilter>(
                              value: filter,
                              label: Text(filter.label),
                            ),
                      )
                      .toList(),
                  selected: <StatisticsFilter>{_selectedFilter},
                  onSelectionChanged: (Set<StatisticsFilter> selection) {
                    setState(() => _selectedFilter = selection.first);
                  },
                ),
              )
              .animate()
              .fadeIn(delay: 160.ms, duration: 320.ms)
              .slideY(begin: 0.14, end: 0),
          const SizedBox(height: 18),
          if (pieEntries.isEmpty)
            const EmptyStateView(
                  icon: Icons.pie_chart_outline_rounded,
                  title: 'Statistika hali bo‘sh',
                  subtitle:
                      'Tranzaksiyalar kirita boshlasangiz, diagrammalar shu yerda jonlanadi.',
                )
                .animate()
                .fadeIn(delay: 240.ms, duration: 340.ms)
                .slideY(begin: 0.16, end: 0)
          else ...<Widget>[
            AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Kategoriya taqsimoti',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 230,
                        child: PieChart(
                          PieChartData(
                            centerSpaceRadius: 48,
                            sectionsSpace: 3,
                            sections: pieEntries.map((entry) {
                              final category = AppCategories.byKey(entry.key);
                              final double percentage = totalExpense == 0
                                  ? 0
                                  : (entry.value / totalExpense) * 100;
                              return PieChartSectionData(
                                color: category.color,
                                value: entry.value,
                                radius: 92,
                                title: '${percentage.round()}%',
                                titleStyle: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              );
                            }).toList(),
                          ),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: pieEntries.map((entry) {
                          final category = AppCategories.byKey(entry.key);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: category.color.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  category.icon,
                                  size: 18,
                                  color: category.color,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${category.title}: ${CurrencyFormatter.format(entry.value, settings.currencyCode)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(delay: 240.ms, duration: 340.ms)
                .slideY(begin: 0.16, end: 0),
            const SizedBox(height: 18),
            AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Trend tahlili',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _InsightTile(
                              label: 'Top kategoriya',
                              value: topCategory,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _InsightTile(
                              label: 'O‘zgarish',
                              value:
                                  '${trend.changePercent.toStringAsFixed(0)}%',
                              color: trend.improving
                                  ? AppColors.income
                                  : AppColors.expense,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        trend.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        trend.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(delay: 320.ms, duration: 340.ms)
                .slideY(begin: 0.16, end: 0),
            const SizedBox(height: 18),
            AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Davr bo‘yicha xarajat',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 250,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: maxY * 1.18,
                            gridData: FlGridData(
                              show: true,
                              horizontalInterval: maxY / 4,
                              drawVerticalLine: false,
                            ),
                            borderData: FlBorderData(show: false),
                            barTouchData: BarTouchData(enabled: true),
                            titlesData: FlTitlesData(
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 42,
                                  interval: maxY / 4,
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget:
                                      (double value, TitleMeta meta) {
                                        final int index = value.toInt();
                                        if (index < 0 ||
                                            index >= buckets.length) {
                                          return const SizedBox.shrink();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                          ),
                                          child: Text(
                                            buckets[index].label,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        );
                                      },
                                ),
                              ),
                            ),
                            barGroups: List<BarChartGroupData>.generate(
                              buckets.length,
                              (int index) => BarChartGroupData(
                                x: index,
                                barRods: <BarChartRodData>[
                                  BarChartRodData(
                                    toY: buckets[index].amount,
                                    width: 20,
                                    borderRadius: BorderRadius.circular(10),
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          duration: const Duration(milliseconds: 550),
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(delay: 400.ms, duration: 340.ms)
                .slideY(begin: 0.16, end: 0),
          ],
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
