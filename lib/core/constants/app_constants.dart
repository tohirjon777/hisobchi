// Purpose: Centralizes app-wide keys, labels, and static defaults.
library;

import 'package:flutter/material.dart';

class AppConstants {
  const AppConstants._();

  static const String appName = 'Hisobchi';

  static const String transactionsBoxName = 'transactions_box';
  static const String budgetBoxName = 'budget_box';
  static const String budgetSettingsKey = 'budget_settings';

  static const String themeModeKey = 'theme_mode';
  static const String currencyCodeKey = 'currency_code';
  static const String reminderEnabledKey = 'reminder_enabled';

  static const int defaultReminderHour = 20;
  static const int defaultReminderMinute = 0;

  static const List<String> supportedCurrencies = <String>['UZS', 'USD', 'EUR'];

  static const TimeOfDay defaultReminderTime = TimeOfDay(
    hour: defaultReminderHour,
    minute: defaultReminderMinute,
  );
}
