// Purpose: Contains reusable business calculations for dashboard and charts.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_categories.dart';
import '../../data/models/transaction_model.dart';

enum StatisticsFilter { weekly, monthly, yearly }

extension StatisticsFilterX on StatisticsFilter {
  String get label {
    switch (this) {
      case StatisticsFilter.weekly:
        return 'Haftalik';
      case StatisticsFilter.monthly:
        return 'Oylik';
      case StatisticsFilter.yearly:
        return 'Yillik';
    }
  }
}

class ChartBucket {
  const ChartBucket({required this.label, required this.amount});

  final String label;
  final double amount;
}

class TrendAnalysis {
  const TrendAnalysis({
    required this.title,
    required this.description,
    required this.changePercent,
    required this.improving,
  });

  final String title;
  final String description;
  final double changePercent;
  final bool improving;
}

class FinanceAnalytics {
  const FinanceAnalytics._();

  static double totalBalance(List<TransactionModel> transactions) {
    return transactions.fold<double>(
      0,
      (double total, TransactionModel transaction) =>
          total +
          (transaction.isIncome ? transaction.amount : -transaction.amount),
    );
  }

  static double incomeForMonth(
    List<TransactionModel> transactions,
    DateTime reference,
  ) {
    return _sum(
      transactions.where(
        (TransactionModel item) =>
            item.isIncome &&
            item.date.year == reference.year &&
            item.date.month == reference.month,
      ),
    );
  }

  static double expenseForMonth(
    List<TransactionModel> transactions,
    DateTime reference,
  ) {
    return _sum(
      transactions.where(
        (TransactionModel item) =>
            item.isExpense &&
            item.date.year == reference.year &&
            item.date.month == reference.month,
      ),
    );
  }

  static List<TransactionModel> recentTransactions(
    List<TransactionModel> transactions, {
    int limit = 5,
  }) {
    return transactions.take(limit).toList(growable: false);
  }

  static Map<String, double> categoryExpensesForMonth(
    List<TransactionModel> transactions,
    DateTime reference,
  ) {
    return categoryExpensesInRange(
      transactions,
      rangeForFilter(StatisticsFilter.monthly, reference),
    );
  }

  static Map<String, double> categoryExpensesInRange(
    List<TransactionModel> transactions,
    DateTimeRange range,
  ) {
    final Map<String, double> totals = <String, double>{};
    for (final TransactionModel item in transactions) {
      if (!item.isExpense || !_isWithinRange(item.date, range)) {
        continue;
      }
      totals.update(
        item.categoryKey,
        (double value) => value + item.amount,
        ifAbsent: () => item.amount,
      );
    }
    return totals;
  }

  static List<MapEntry<String, double>> sortedCategoryExpenses(
    List<TransactionModel> transactions,
    DateTimeRange range,
  ) {
    final List<MapEntry<String, double>> entries = categoryExpensesInRange(
      transactions,
      range,
    ).entries.toList(growable: false);
    entries.sort((
      MapEntry<String, double> left,
      MapEntry<String, double> right,
    ) {
      return right.value.compareTo(left.value);
    });
    return entries;
  }

  static double categoryExpenseForMonth(
    List<TransactionModel> transactions,
    String categoryKey,
    DateTime reference,
  ) {
    return transactions
        .where(
          (TransactionModel item) =>
              item.isExpense &&
              item.categoryKey == categoryKey &&
              item.date.year == reference.year &&
              item.date.month == reference.month,
        )
        .fold<double>(
          0,
          (double total, TransactionModel item) => total + item.amount,
        );
  }

  static DateTimeRange rangeForFilter(
    StatisticsFilter filter, [
    DateTime? reference,
  ]) {
    final DateTime now = reference ?? DateTime.now();
    switch (filter) {
      case StatisticsFilter.weekly:
        final DateTime end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        final DateTime start = end.subtract(const Duration(days: 6));
        return DateTimeRange(start: start, end: end);
      case StatisticsFilter.monthly:
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
        );
      case StatisticsFilter.yearly:
        return DateTimeRange(
          start: DateTime(now.year, 1, 1),
          end: DateTime(now.year, 12, 31, 23, 59, 59),
        );
    }
  }

  static DateTimeRange previousRangeForFilter(
    StatisticsFilter filter, [
    DateTime? reference,
  ]) {
    final DateTime now = reference ?? DateTime.now();
    switch (filter) {
      case StatisticsFilter.weekly:
        final DateTimeRange current = rangeForFilter(filter, now);
        return DateTimeRange(
          start: current.start.subtract(const Duration(days: 7)),
          end: current.end.subtract(const Duration(days: 7)),
        );
      case StatisticsFilter.monthly:
        final DateTime previousMonth = DateTime(now.year, now.month - 1, 1);
        return rangeForFilter(StatisticsFilter.monthly, previousMonth);
      case StatisticsFilter.yearly:
        return rangeForFilter(
          StatisticsFilter.yearly,
          DateTime(now.year - 1, 1, 1),
        );
    }
  }

  static TrendAnalysis buildTrendAnalysis(
    List<TransactionModel> transactions,
    StatisticsFilter filter,
  ) {
    final DateTimeRange currentRange = rangeForFilter(filter);
    final DateTimeRange previousRange = previousRangeForFilter(filter);

    final double currentExpense = _sumExpenseInRange(
      transactions,
      currentRange,
    );
    final double previousExpense = _sumExpenseInRange(
      transactions,
      previousRange,
    );

    if (currentExpense == 0 && previousExpense == 0) {
      return const TrendAnalysis(
        title: 'Trend hali shakllanmagan',
        description:
            'Yangi tranzaksiyalar qo‘shilgach xarajat trendi shu yerda ko‘rinadi.',
        changePercent: 0,
        improving: true,
      );
    }

    final double denominator = previousExpense == 0
        ? currentExpense
        : previousExpense;
    final double deltaPercent = denominator == 0
        ? 0
        : ((currentExpense - previousExpense) / denominator) * 100;
    final bool improving = currentExpense <= previousExpense;

    return TrendAnalysis(
      title: improving ? 'Xarajat nazoratda' : 'Xarajat oshgan',
      description: improving
          ? 'Oldingi davrga nisbatan kamroq sarfladingiz. Shu tempni saqlang.'
          : 'Oldingi davrga nisbatan ko‘proq sarflandingiz. Eng katta toifani ko‘zdan kechiring.',
      changePercent: deltaPercent.abs(),
      improving: improving,
    );
  }

  static List<ChartBucket> chartBuckets(
    List<TransactionModel> transactions,
    StatisticsFilter filter,
  ) {
    final DateTime now = DateTime.now();

    switch (filter) {
      case StatisticsFilter.weekly:
        final DateTime start = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 6));
        return List<ChartBucket>.generate(7, (int index) {
          final DateTime day = start.add(Duration(days: index));
          final double amount = transactions
              .where(
                (TransactionModel item) =>
                    item.isExpense &&
                    item.date.year == day.year &&
                    item.date.month == day.month &&
                    item.date.day == day.day,
              )
              .fold<double>(
                0,
                (double total, TransactionModel item) => total + item.amount,
              );
          return ChartBucket(
            label: DateFormat.E('uz_UZ').format(day),
            amount: amount,
          );
        });
      case StatisticsFilter.monthly:
        final int totalDays = DateUtils.getDaysInMonth(now.year, now.month);
        final List<ChartBucket> items = <ChartBucket>[];
        for (int dayStart = 1; dayStart <= totalDays; dayStart += 7) {
          final int dayEnd = math.min(dayStart + 6, totalDays);
          final double amount = transactions
              .where(
                (TransactionModel item) =>
                    item.isExpense &&
                    item.date.year == now.year &&
                    item.date.month == now.month &&
                    item.date.day >= dayStart &&
                    item.date.day <= dayEnd,
              )
              .fold<double>(
                0,
                (double total, TransactionModel item) => total + item.amount,
              );
          items.add(ChartBucket(label: '$dayStart-$dayEnd', amount: amount));
        }
        return items;
      case StatisticsFilter.yearly:
        return List<ChartBucket>.generate(12, (int index) {
          final int month = index + 1;
          final double amount = transactions
              .where(
                (TransactionModel item) =>
                    item.isExpense &&
                    item.date.year == now.year &&
                    item.date.month == month,
              )
              .fold<double>(
                0,
                (double total, TransactionModel item) => total + item.amount,
              );
          return ChartBucket(
            label: DateFormat.MMM('uz_UZ').format(DateTime(now.year, month)),
            amount: amount,
          );
        });
    }
  }

  static String topCategoryLabel(
    List<TransactionModel> transactions,
    DateTimeRange range,
  ) {
    final List<MapEntry<String, double>> entries = sortedCategoryExpenses(
      transactions,
      range,
    );
    if (entries.isEmpty) {
      return 'No data';
    }
    return AppCategories.byKey(entries.first.key).title;
  }

  static bool _isWithinRange(DateTime date, DateTimeRange range) {
    return !date.isBefore(range.start) && !date.isAfter(range.end);
  }

  static double _sumExpenseInRange(
    List<TransactionModel> transactions,
    DateTimeRange range,
  ) {
    return _sum(
      transactions.where(
        (TransactionModel item) =>
            item.isExpense && _isWithinRange(item.date, range),
      ),
    );
  }

  static double _sum(Iterable<TransactionModel> transactions) {
    return transactions.fold<double>(
      0,
      (double total, TransactionModel item) => total + item.amount,
    );
  }
}
