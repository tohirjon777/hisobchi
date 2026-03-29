// Purpose: Stores presentation and reminder preferences persisted in SharedPreferences.
library;

import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.currencyCode,
    required this.reminderEnabled,
  });

  factory AppSettings.initial() {
    return const AppSettings(
      themeMode: ThemeMode.system,
      currencyCode: 'UZS',
      reminderEnabled: false,
    );
  }

  final ThemeMode themeMode;
  final String currencyCode;
  final bool reminderEnabled;

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? currencyCode,
    bool? reminderEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      currencyCode: currencyCode ?? this.currencyCode,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }
}
